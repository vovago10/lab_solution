import { DynamoDBClient, ScanCommand } from "@aws-sdk/client-dynamodb";

const client = new DynamoDBClient({ region: process.env.REGION });

export const handler = async (event) => {
  try {
    const data = await client.send(new ScanCommand({ TableName: process.env.TABLE_NAME }));
    
    const authors = data.Items.map(item => ({
      id: item.id ? item.id.S : null,
      firstName: item.firstName ? item.firstName.S : null,
      lastName: item.lastName ? item.lastName.S : null
    }));
    
    return {
      statusCode: 200,
      headers: { 
        "Content-Type": "application/json", 
        "Access-Control-Allow-Origin": "*" 
      },
      body: JSON.stringify(authors)
    };
    
  } catch (err) {
    console.error("Error fetching authors:", err);
    
    return { 
      statusCode: 500, 
      // ТЕПЕР CORS Є І В ПОМИЛЦІ! Фронтенд скаже тобі дякую.
      headers: { 
        "Content-Type": "application/json", 
        "Access-Control-Allow-Origin": "*" 
      },
      body: JSON.stringify({ message: "Error fetching authors", details: err.message }) 
    };
  }
};