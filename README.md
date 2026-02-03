MediCare - Trợ lý Y tế & Giải mã Đơn thuốc (Technical Demo)

Đây là bản Demo Kỹ thuật (Proof of Concept) cho dự án khởi nghiệp MediCare. Ứng dụng minh họa khả năng ứng dụng AI tạo sinh (Generative AI) để giải quyết các vấn đề y tế thực tiễn.

Key features:
1. AI Chatbot (trợ lý Y tế):
- Sử dụng mô hình Gemini 2.5 Flash
- Trả lời các câu hỏi thường thức về y tế, thuốc men.
- Được tích hợp "Luật an toàn" (System Instructions) để từ chối đưa ra lời khuyên điều trị cá nhân.
2. AI-OCR Scanner (not yet)
- VLM + OCR
- Khả năng đọc hiểu chữ viết tay của bác sĩ vầ trích xuất thông tin thuốc (Tên, Liều lượng, Cách dùng) từ ảnh chụp.

*Dùng gói Free Tier Sinh viên - API key không lưu trữ ở Public Repo

---------------
Dự án áp dụng mô hình Clien-side Generative AI Integration - Direct API call
- Frontend: Flutter (Dart)
- AI Engine: Google Gemini API (Gọi trực tiếp từ  SDK google_generative_ai).
Lý do:
- Tối ưu hoá tốc độ phát triển (Rapid Prototyping) cho cuộc thi.
- Tận dụng hạn ngạch miễn phí (Free Tier) của Google AI Studio - Không cần lập Billing/Credit Card cho Cloud Functions (Blaze Plan).
- *Trong môi trường sản xuất, API Key sẽ được chuyển sang xử lý tại Backend (Firebase Cloud Functions) để đảm bảo bảo mật.

----------------
Flutter SDK: Phiên bản 3.0.0 trở lên (Y/c Dart 3)
Thiết bị: Máy ảo Android (Android Emulator)/ Web (1 số tính năng xử lý ảnh có thể cần cấu hình thêm).
