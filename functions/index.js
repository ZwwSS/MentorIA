const { onRequest, onCall } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const { defineSecret } = require("firebase-functions/params");
const { MercadoPagoConfig, Payment, Preference } = require('mercadopago');

admin.initializeApp();

// 🔐 1. Conectamos con la bóveda de Google Cloud
const mpToken = defineSecret("MP_ACCESS_TOKEN");
const openAiKey = defineSecret("OPENAI_API_KEY");
const migoToken = defineSecret("MIGO_API_TOKEN");

// ============================================================================
// 1. WEBHOOK DE MERCADO PAGO (El que ya tenías, pero ahora blindado 🛡️)
// ============================================================================
exports.webhookMercadoPago = onRequest({ cors: true, secrets: [mpToken] }, async (req, res) => {

    // 💡 INICIALIZAMOS ADENTRO: Así puede leer el secreto
    const client = new MercadoPagoConfig({
        accessToken: mpToken.value()
    });

    const paymentId = req.body.data ? req.body.data.id : (req.body.resource ? req.body.resource.split('/').pop() : null);
    const type = req.body.type || req.body.topic;

    console.log(`🚀 Webhook recibido. Tipo: ${type}, ID: ${paymentId}`);

    if (type === "payment" && paymentId) {
        const payment = new Payment(client);

        try {
            const p = await payment.get({ id: paymentId });

            if (p.status === "approved") {
                const uid = p.external_reference;

                if (!uid) {
                    console.error("❌ Error: El pago no tiene external_reference (UID).");
                    return res.sendStatus(200);
                }

                await admin.firestore().collection("users").doc(uid).set({
                    esPremium: true,
                    fecha_pago: admin.firestore.FieldValue.serverTimestamp(),
                    monto_pago: p.transaction_amount,
                    id_transaccion: paymentId,
                    metodo_pago: p.payment_method_id
                }, { merge: true });

                console.log(`✅ ¡Pago confirmado! Usuario ${uid} ahora es Premium.`);
            } else {
                console.log(`⏳ Pago ${paymentId} recibido con estado: ${p.status}`);
            }
        } catch (error) {
            console.error("❌ Error al consultar el pago en Mercado Pago:", error.message);
        }
    }

    res.sendStatus(200);
});

// ============================================================================
// 2. CREAR PREFERENCIA DE PAGO (Para que Flutter no tenga la llave de MP)
// ============================================================================
exports.crearPreferenciaPago = onCall({ secrets: [mpToken] }, async (request) => {
    const { uid, email } = request.data;

    const client = new MercadoPagoConfig({ accessToken: mpToken.value() });
    const preference = new Preference(client);

    try {
        const body = {
            items: [{
                title: "Informe Vocacional MentorIA",
                quantity: 1,
                unit_price: 10.00,
                currency_id: "PEN"
            }],
            external_reference: uid,
            payer: { email: email },
            back_urls: {
                success: "mentoria://success",
                pending: "mentoria://success",
                failure: "https://www.google.com"
            },
            auto_return: "approved",
        };

        const result = await preference.create({ body });
        return { success: true, init_point: result.init_point };
    } catch (error) {
        console.error("Error creando preferencia:", error);
        return { success: false, error: "No se pudo crear el pago" };
    }
});

// ============================================================================
// 3. OBTENER ANÁLISIS IA (Para ocultar la llave de OpenAI)
// ============================================================================
exports.obtenerAnalisisVocacional = onCall({ secrets: [openAiKey], timeoutSeconds: 60 }, async (request) => {
    const { prompt } = request.data;

    try {
        const response = await fetch("https://api.openai.com/v1/chat/completions", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Authorization": `Bearer ${openAiKey.value()}`
            },
            body: JSON.stringify({
                model: "gpt-4o",
                messages: [
                    { role: "system", content: "Eres un psicólogo vocacional que genera reportes técnicos en formato JSON." },
                    { role: "user", content: prompt }
                ],
                temperature: 0.85,
            })
        });

        const data = await response.json();
        return { success: true, resultado: data.choices[0].message.content };
    } catch (error) {
        console.error("Error IA:", error);
        return { success: false, error: "Falla al conectar con la IA" };
    }
});

// ============================================================================
// 4. CONSULTAR DNI EN MIGO API (Para ocultar el token de Migo)
// ============================================================================
exports.consultarDni = onCall({ secrets: [migoToken] }, async (request) => {
    const { dni } = request.data;

    try {
        const response = await fetch("https://api.migo.pe/api/v1/dni", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Accept": "application/json"
            },
            body: JSON.stringify({
                token: migoToken.value(),
                dni: dni
            })
        });

        const data = await response.json();
        return { success: true, data: data };
    } catch (error) {
        console.error("Error Migo API:", error);
        return { success: false, error: "Falla al consultar DNI" };
    }
});
exports.chatBotVocacional = onCall({ secrets: [openAiKey], timeoutSeconds: 60 }, async (request) => {
    // Recibimos la lista completa de mensajes (el historial)
    const { mensajes } = request.data;

    try {
        const response = await fetch("https://api.openai.com/v1/chat/completions", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Authorization": `Bearer ${openAiKey.value()}`
            },
            body: JSON.stringify({
                model: "gpt-3.5-turbo", // Mantuve tu modelo original
                messages: mensajes,
                temperature: 0.7,
            })
        });

        const data = await response.json();
        return { success: true, resultado: data.choices[0].message.content };
    } catch (error) {
        console.error("Error IA Chatbot:", error);
        return { success: false, error: "Falla al conectar con la IA" };
    }
});