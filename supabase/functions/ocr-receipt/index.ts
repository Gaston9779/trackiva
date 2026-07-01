import OpenAI from "npm:openai";

const openai = new OpenAI({ apiKey: Deno.env.get("OPENAI_API_KEY") });
const allowedModels = new Set(["gpt-5.4-mini", "gpt-5.4-nano"]);
const corsHeaders = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-allow-headers": "authorization, content-type",
};

const schema = {
  type: "object",
  additionalProperties: false,
  required: [
    "data",
    "ora",
    "importo_totale",
    "partita_iva_emittente",
    "merchant_name",
    "categoria_spesa",
    "payment_method",
    "confidence",
    "field_confidence",
    "warnings",
    "raw_text",
  ],
  properties: {
    data: { type: ["string", "null"] },
    ora: { type: ["string", "null"] },
    importo_totale: { type: ["number", "null"] },
    partita_iva_emittente: { type: ["string", "null"] },
    merchant_name: { type: ["string", "null"] },
    categoria_spesa: {
      enum: [
        "carburante",
        "pedaggio",
        "parcheggio",
        "ristorante",
        "bar_autogrill",
        "hotel",
        "dogana",
        "vignetta",
        "traforo",
        "traghetto",
        "ztl",
        "lavaggio",
        "manutenzione",
        "ricarica_elettrica",
        "altro",
      ],
    },
    payment_method: {
      enum: ["cash", "card", "telepass", "company_card", "unknown"],
    },
    confidence: { type: "number", minimum: 0, maximum: 1 },
    field_confidence: {
      type: "object",
      additionalProperties: { type: "number", minimum: 0, maximum: 1 },
    },
    warnings: { type: "array", items: { type: "string" } },
    raw_text: { type: "string" },
  },
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return new Response("Method not allowed", {
      status: 405,
      headers: corsHeaders,
    });
  }

  const form = await request.formData();
  const image = form.get("image");
  if (!(image instanceof File)) {
    return Response.json(
      { error: "Missing image file" },
      { status: 400, headers: corsHeaders },
    );
  }

  const bytes = new Uint8Array(await image.arrayBuffer());
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  const base64 = btoa(binary);
  const mime = image.type || "image/jpeg";

  const requestedModel = Deno.env.get("OPENAI_OCR_MODEL") || "gpt-5.4-mini";
  const model = allowedModels.has(requestedModel)
    ? requestedModel
    : "gpt-5.4-mini";

  const response = await openai.responses.create({
    model,
    input: [
      {
        role: "system",
        content:
          "Estrai dati da scontrini fiscali italiani. Non inventare dati: usa null e warning quando non sei certo.",
      },
      {
        role: "user",
        content: [
          {
            type: "input_text",
            text:
              "Restituisci solo JSON conforme allo schema. Normalizza data YYYY-MM-DD, ora HH:mm e partita IVA a 11 cifre se presente.",
          },
          {
            type: "input_image",
            image_url: `data:${mime};base64,${base64}`,
          },
        ],
      },
    ],
    text: {
      format: {
        type: "json_schema",
        name: "receipt_ocr",
        strict: true,
        schema,
      },
    },
  });

  return new Response(response.output_text, {
    headers: { ...corsHeaders, "content-type": "application/json" },
  });
});
