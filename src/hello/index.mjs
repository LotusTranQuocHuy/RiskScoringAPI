// GET /hello: Lambda tạm thời của tuần 2, chỉ để kiểm tra pipeline deploy.
// Không đọc khóa HMAC, không truy cập DynamoDB.
export const handler = async (event) => {
  return {
    statusCode: 200,
    headers: { 'content-type': 'application/json; charset=utf-8' },
    body: JSON.stringify({
      message: 'Xin chào từ Risk Scoring API',
      env: process.env.APP_ENV,
      request_id: event?.requestContext?.requestId ?? null,
      time: new Date().toISOString(),
    }),
  };
};
