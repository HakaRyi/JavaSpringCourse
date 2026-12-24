import { Link } from 'react-router-dom';
import { BookOpen, Code2, Sparkles } from 'lucide-react';

export function Footer() {
  return (
    <footer className="mt-auto border-t-2 border-[var(--border-ink)] bg-[var(--bg-band-plum)] text-[var(--text-on-plum)]">
      <div className="mx-auto max-w-[1200px] px-4 py-12 sm:px-6">
        <div className="grid grid-cols-1 gap-8 md:grid-cols-12">
          <div className="md:col-span-5">
            <Link to="/" className="inline-flex items-center gap-3">
              <img
                src="/images/cartoon_leaf_pen_logo.jpg"
                alt="SpringLeaf Cartoon Academy"
                className="h-11 w-11 rounded-2xl border-2 border-[#f7edff] object-cover"
              />
              <div>
                <p className="font-[var(--font-display)] text-xl leading-none text-white">
                  SpringLeaf Cartoon Academy
                </p>
                <p className="mt-1 text-xs font-medium text-[#d4bcf7]">
                  Học Java &amp; Spring Boot 4.2 bằng tư duy giải quyết vấn đề
                </p>
              </div>
            </Link>
            <p className="mt-4 max-w-md text-sm leading-relaxed text-[#d4bcf7]">
              Lộ trình 7 mô-đun · 36 bài học · 72 câu hỏi Check-in theo phương pháp
              Problem-Driven Teaching. Đi từ Java Core 21/25 và bài toán thực tế đến cơ chế
              lõi của Spring Framework 7, Spring Security 7, JPA 4 và Testcontainers 2.0.
            </p>
          </div>

          <div className="md:col-span-3">
            <h3 className="font-[var(--font-display)] text-base text-white">Điều hướng</h3>
            <ul className="mt-3 space-y-2 text-sm text-[#d4bcf7]">
              <li>
                <Link to="/" className="hover:text-spring-leaf transition-colors">
                  Trang chủ &amp; Tiến độ
                </Link>
              </li>
              <li>
                <Link to="/courses" className="hover:text-spring-leaf transition-colors">
                  Danh sách 7 mô-đun
                </Link>
              </li>
              <li>
                <Link
                  to="/courses/module-0-java-core-va-java-21-25-hien-dai"
                  className="hover:text-spring-leaf transition-colors"
                >
                  Bắt đầu từ Mô-đun 0 (Java Core)
                </Link>
              </li>
            </ul>
          </div>

          <div className="md:col-span-4">
            <h3 className="font-[var(--font-display)] text-base text-white">
              Chuẩn kiến trúc LMS
            </h3>
            <ul className="mt-3 space-y-2.5 text-sm text-[#d4bcf7]">
              <li className="flex items-center gap-2">
                <BookOpen className="h-4 w-4 text-spring-leaf shrink-0" />
                <span>36 bài học 8 phần Problem-Driven Teaching</span>
              </li>
              <li className="flex items-center gap-2">
                <Code2 className="h-4 w-4 text-spring-leaf shrink-0" />
                <span>Ví dụ Spring Boot 4.2 &amp; Java 21–25 LTS</span>
              </li>
              <li className="flex items-center gap-2">
                <Sparkles className="h-4 w-4 text-spring-leaf shrink-0" />
                <span>Theo dõi tiến độ &amp; ghi chú lưu vào PostgreSQL</span>
              </li>
            </ul>
          </div>
        </div>

        <div className="mt-10 flex flex-col gap-2 border-t border-[#513d6f] pt-6 text-xs text-[#d4bcf7] sm:flex-row sm:items-center sm:justify-between">
          <p>Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.</p>
          <p>© 2026 SpringLeaf Cartoon Academy — Giáo trình Chuẩn 2026</p>
        </div>
      </div>
    </footer>
  );
}
