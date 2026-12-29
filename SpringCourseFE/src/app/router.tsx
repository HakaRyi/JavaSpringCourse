import { createBrowserRouter, Link } from 'react-router-dom';
import { MainLayout } from '../components/layout/MainLayout';
import { ProtectedRoute } from '../components/auth/ProtectedRoute';
import { HomePage } from '../features/home/pages/HomePage';
import { CoursesPage } from '../features/courses/pages/CoursesPage';
import { CourseDetailPage } from '../features/courses/pages/CourseDetailPage';
import { LessonReaderPage } from '../features/lessons/pages/LessonReaderPage';
import { AuthPage } from '../features/auth/pages/AuthPage';
import { ExamsPage } from '../features/quizzes/pages/ExamsPage';
import { QuizRunnerPage } from '../features/quizzes/pages/QuizRunnerPage';

function NotFoundPage() {
  return (
    <div className="mx-auto max-w-[700px] px-4 py-20 text-center sm:px-6">
      <div className="cartoon-border cartoon-shadow rounded-[26px] bg-[var(--bg-surface)] p-10">
        <p className="font-[var(--font-display)] text-6xl text-[var(--accent-primary)]">
          404
        </p>
        <h1 className="mt-3 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
          Trang bạn tìm không tồn tại
        </h1>
        <p className="mt-2 text-sm text-[var(--text-muted)]">
          Hãy quay về Trang chủ hoặc danh sách 6 mô-đun Spring Boot 4.2.
        </p>
        <div className="mt-6 flex flex-wrap justify-center gap-3">
          <Link
            to="/"
            className="cartoon-btn cartoon-border cartoon-shadow-sm rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
          >
            Về Trang chủ
          </Link>
          <Link
            to="/courses"
            className="cartoon-btn cartoon-border cartoon-shadow-sm rounded-full bg-[var(--bg-surface-low)] px-5 py-2.5 text-sm font-bold text-[var(--text-heading)]"
          >
            Danh sách khóa học
          </Link>
        </div>
      </div>
    </div>
  );
}

export const router = createBrowserRouter([
  {
    path: '/auth',
    element: <AuthPage />,
  },
  {
    path: '/login',
    element: <AuthPage defaultTab="login" />,
  },
  {
    path: '/register',
    element: <AuthPage defaultTab="register" />,
  },
  {
    path: '/',
    element: <MainLayout />,
    children: [
      {
        index: true,
        element: <HomePage />,
      },
      {
        path: 'courses',
        element: <CoursesPage />,
      },
      {
        path: 'courses/:slug',
        element: <CourseDetailPage />,
      },
      {
        path: 'lessons/:slug',
        element: (
          <ProtectedRoute>
            <LessonReaderPage />
          </ProtectedRoute>
        ),
      },
      {
        path: 'exams',
        element: <ExamsPage />,
      },
      {
        path: 'exams/:slug',
        element: (
          <ProtectedRoute>
            <QuizRunnerPage />
          </ProtectedRoute>
        ),
      },
      {
        path: 'quizzes/:slug',
        element: (
          <ProtectedRoute>
            <QuizRunnerPage />
          </ProtectedRoute>
        ),
      },
      {
        path: '*',
        element: <NotFoundPage />,
      },
    ],
  },
]);
