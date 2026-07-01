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
    "summary",
    "anomaly_notes",
    "accountant_message",
    "missing_items",
    "confidence",
  ],
  properties: {
    summary: { type: "string" },
    anomaly_notes: { type: "array", items: { type: "string" } },
    accountant_message: { type: "string" },
    missing_items: { type: "array", items: { type: "string" } },
    confidence: { type: "number", minimum: 0, maximum: 1 },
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

  const payload = await request.json();
  const requestedModel = Deno.env.get("OPENAI_REPORT_MODEL") || "gpt-5.4-nano";
  const model = allowedModels.has(requestedModel)
    ? requestedModel
    : "gpt-5.4-nano";

  const response = await openai.responses.create({
    model,
    input: [
      {
        role: "system",
        content:
          "Aiuti a preparare report trasferte e spese per professionisti italiani. Non inventare importi, date o dati fiscali.",
      },
      {
        role: "user",
        content:
          "Genera riepilogo, note anomalie e messaggio commercialista dai dati JSON seguenti:\n" +
          JSON.stringify(payload),
      },
    ],
    text: {
      format: {
        type: "json_schema",
        name: "monthly_report_assistant",
        strict: true,
        schema,
      },
    },
  });

  return new Response(response.output_text, {
    headers: { ...corsHeaders, "content-type": "application/json" },
  });
});

