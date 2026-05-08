import { DynamoDBClient, DeleteItemCommand } from "@aws-sdk/client-dynamodb";

const client = new DynamoDBClient({ region: process.env.REGION });

export const handler = async (event) => {
  // Дістаємо ID з URL (наприклад, /courses/123)
  const courseId = event.pathParameters ? event.pathParameters.id : "1";
  
  const params = { 
    TableName: process.env.TABLE_NAME, 
    Key: { "id": { S: courseId } } 
  };
  
  try {
    await client.send(new DeleteItemCommand(params));
    
    return {
      statusCode: 200,
      headers: { 
        "Content-Type": "application/json", 
        "Access-Control-Allow-Origin": "*" 
      },
      body: JSON.stringify({ message: `Course ${courseId} deleted successfully` })
    };
  } catch (err) {
    console.error("Error deleting course:", err); // Логуємо помилку в CloudWatch
    
    return { 
      statusCode: 500, 
      headers: { 
        "Content-Type": "application/json", 
        "Access-Control-Allow-Origin": "*" 
      },
      body: JSON.stringify({ message: "Error deleting course", details: err.message }) 
    };
  }
};