// Skeleton Edge Function. Configure GOOGLE_ROUTES_API_KEY before using it.
// Expected output matches RouteEnrichmentService.fromJson in Flutter.

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return new Response("Method not allowed", { status: 405 });
  }

  const googleKey = Deno.env.get("GOOGLE_ROUTES_API_KEY");
  if (!googleKey) {
    return Response.json(
      {
        provider: "none",
        distance_km: null,
        duration_minutes: null,
        toll_detected: false,
        toll_estimated_amount: null,
        confidence: 0,
        warning: "GOOGLE_ROUTES_API_KEY non configurata",
      },
      { status: 503 },
    );
  }

  return Response.json(
    {
      provider: "google_routes_pending",
      distance_km: null,
      duration_minutes: null,
      toll_detected: false,
      toll_estimated_amount: null,
      confidence: 0,
      warning: "Implementare chiamata Routes API computeRoutes.",
    },
    { status: 501 },
  );
});

