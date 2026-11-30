// Hoạt động ngoại khoá và sự kiện trong năm (người phụ trách dự án gửi tài liệu "Chương trình ngoại khoá" và
// "Sự kiện trong năm" của trường ngày 30/11/2026, QUYET-DINH Q44). Mọi cơ sở có đủ, trừ "Kỹ năng an toàn":
// Kim Mã không có. Không viết thêm hoạt động, số buổi hay độ tuổi mà tài liệu không ghi.
import type { HaiNgu } from './co-so';

export type HoatDong = { ten: HaiNgu; mo: HaiNgu; khongCo?: string[] };

export const HOAT_DONG: HoatDong[] = [
  { ten: { vi: 'Âm nhạc', en: 'Music' },
    mo: { vi: 'Hát, vận động theo nhạc và làm quen nhạc cụ.', en: 'Singing, moving to music and trying out instruments.' } },
  { ten: { vi: 'Kỹ năng an toàn', en: 'Safety skills' },
    mo: { vi: 'Nhận biết nguy cơ, thực hành cách phản ứng và tìm sự giúp đỡ.', en: 'Recognising risks, practising how to respond and how to ask for help.' },
    khongCo: ['kim-ma'] },
  { ten: { vi: 'Khoa học', en: 'Science' },
    mo: { vi: 'Thí nghiệm gần gũi: quan sát, dự đoán, đặt câu hỏi.', en: 'Simple experiments: observing, predicting, asking questions.' } },
  { ten: { vi: 'Robotics', en: 'Robotics' },
    mo: { vi: 'Làm quen tư duy lập trình qua hoạt động hợp lứa tuổi.', en: 'A first taste of coding logic through age-appropriate play.' } },
  { ten: { vi: 'Sáng tạo nghệ thuật', en: 'Creative arts' },
    mo: { vi: 'Vẽ, làm thủ công, nuôi dưỡng trí tưởng tượng và thẩm mỹ.', en: 'Drawing and crafts that grow imagination and a sense of beauty.' } },
  { ten: { vi: 'Nấu ăn', en: 'Cooking' },
    mo: { vi: 'Tự tay chuẩn bị món ăn đơn giản, tập khéo léo và hợp tác.', en: 'Preparing simple dishes by hand, building dexterity and teamwork.' } },
  { ten: { vi: 'Thể chất', en: 'Physical activity' },
    mo: { vi: 'Chạy, bật, ném, giữ thăng bằng và phối hợp vận động.', en: 'Running, jumping, throwing, balancing and coordination.' } },
  { ten: { vi: 'Storytelling', en: 'Storytelling' },
    mo: { vi: 'Nghe kể chuyện, tập ghi nhớ, tưởng tượng và kể lại.', en: 'Listening to stories, remembering, imagining and retelling.' } },
  { ten: { vi: 'Thư viện', en: 'Library time' },
    mo: { vi: 'Các lớp lớn tự chọn sách, khám phá chủ đề mình thích.', en: 'Older classes choose their own books and explore topics they like.' } },
  { ten: { vi: 'Casa Talk Show', en: 'Casa Talk Show' },
    mo: { vi: 'Bé trò chuyện, chia sẻ suy nghĩ trước cô và các bạn.', en: 'Children talk and share their ideas in front of teachers and friends.' } },
  { ten: { vi: 'Casa Tranh tài', en: 'Casa Challenge' },
    mo: { vi: 'Thử thách về toán, ngôn ngữ, khoa học và đời sống.', en: 'Challenges in maths, language, science and everyday life.' } },
  { ten: { vi: 'Hoạt động theo House', en: 'House activities' },
    mo: { vi: 'Bé chơi, thử sức và cổ vũ theo nhóm House, tập tinh thần đồng đội.', en: 'Children play, compete and cheer in House teams, learning team spirit.' } },
];

export const SU_KIEN: { so: string; ten: HaiNgu; mo: HaiNgu }[] = [
  { so: '6', ten: { vi: 'chuyến dã ngoại mỗi năm học', en: 'field trips a school year' },
    mo: { vi: 'Trang trại, bảo tàng, nhà sách, khu vui chơi ngoài trời…', en: 'Farms, museums, bookshops, outdoor play areas…' } },
  { so: '6', ten: { vi: 'ngày hội tại trường', en: 'school celebrations' },
    mo: { vi: 'Khai giảng, Trung thu, Hoá trang, Giáng sinh, Tết Nguyên đán, Quốc tế Thiếu nhi.', en: 'First day of school, Mid-Autumn, Dress-up Day, Christmas, Lunar New Year, Children’s Day.' } },
  { so: '1', ten: { vi: 'sự kiện mùa đông', en: 'winter event' },
    mo: { vi: 'Toàn trường, có thể là Ngày hội Thể thao hoặc Hội chợ Tết.', en: 'For the whole school: a Sports Day or a Lunar New Year fair.' } },
  { so: '1', ten: { vi: 'Đại nhạc hội mùa hè', en: 'summer concert' },
    mo: { vi: 'Các con biểu diễn tiết mục chuẩn bị trong năm. Lễ tốt nghiệp khối tiền tiểu học tổ chức cùng dịp, vào tháng 5.', en: 'Children perform what they have prepared during the year. The pre-primary graduation is held at the same event, in May.' } },
];
