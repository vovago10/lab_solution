import https from 'https';
import { URL } from 'url';

export const handler = async (event) => {
    try {
        console.log('Event:', JSON.stringify(event));
        
        if (!event.Records?. [0]?.Sns) {
            console.error('Invalid SNS event structure');
            return { statusCode: 400, body: 'Invalid SNS event' };
        }

        const webhookUrl = process.env.SLACK_WEBHOOK_URL;
        if (!webhookUrl) {
            console.error('SLACK_WEBHOOK_URL environment variable not set');
            return { statusCode: 500, body: 'Webhook URL not configured' };
        }

        const message = event.Records[0].Sns.Message;
        
        let parsedMessage = message;
        try {
            parsedMessage = JSON.parse(message);
        } catch (e) {
            // Not JSON, use raw string
        }

        let slackText = message;
        if (parsedMessage && typeof parsedMessage === 'object' && parsedMessage.AlarmName) {
            const { AlarmName, NewStateValue, NewStateReason } = parsedMessage;
            slackText = `*Alarm Triggered:* ${AlarmName}\n*State:* ${NewStateValue}\n*Reason:* ${NewStateReason}`;
        } else {
            slackText = typeof parsedMessage === 'string' ? parsedMessage : JSON.stringify(parsedMessage, null, 2);
        }

        const payload = JSON.stringify({ text: slackText });
        const parsedUrl = new URL(webhookUrl);

        const options = {
            hostname: parsedUrl.hostname,
            path: parsedUrl.pathname + parsedUrl.search,
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Content-Length': Buffer.byteLength(payload)
            }
        };

        const result = await new Promise((resolve, reject) => {
            const req = https.request(options, (res) => {
                let body = '';
                res.on('data', (chunk) => body += chunk);
                res.on('end', () => {
                    if (res.statusCode < 200 || res.statusCode >= 300) {
                        reject(new Error(`Slack API returned status ${res.statusCode}: ${body}`));
                    }
                    resolve(body);
                });
            });
            req.on('error', (e) => reject(e));
            req.write(payload);
            req.end();
        });

        console.log('Successfully sent to Slack:', result);
        return { statusCode: 200, body: 'Message sent to Slack' };
    } catch (error) {
        console.error('Error sending to Slack:', error.message);
        throw error;
    }
};