// Retired December 1, 2026. Original source is preserved in Git and the retirement archive.
Deno.serve(() => Response.json({ error: "This signing-session service has been retired." }, { status: 410, headers: { "cache-control": "no-store" } }));
