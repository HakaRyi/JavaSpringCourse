WITH l37 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t09-retrieval-fundamentals', '#rag-t09', 37, 10,
        '09 · Nguyên lý truy xuất (Retrieval fundamentals): Độ phủ trước, đa dạng sau & đừng chép ngưỡng điểm trên mạng',
        'Nắm 5 núm vặn của truy xuất (k, metric, score threshold, MMR λ, filters), sự khác nhau giữa top-k thuần túy với MMR và cạm bẫy coi điểm tương đồng là xác suất.',
        20,
        'Biết lọc metadata trước khi tìm, chọn k=20–50 để rerank rồi giữ 3–8 gửi LLM, dùng MMR tránh trùng ý và tự hiệu chuẩn ngưỡng điểm trên bộ eval riêng.',
        'Lấy `top-k` chỉ theo điểm tương đồng cao nhất hay trả về 4 đoạn gần giống hệt nhau từ cùng một mục tài liệu; còn copy ngưỡng cứng `0.82` từ blog về dùng dễ khiến hệ thống bỏ sót sạch tài liệu đúng hoặc giữ toàn rác.',
        'Truy xuất (`Retrieval`) quyết định **LLM được phép biết những gì** — hãy tối ưu **độ bao phủ (`recall`) trước** (lấy rộng 20–50 ứng viên), sau đó lọc đa dạng (`MMR`) và tinh gọn **3–8 đoạn** đưa cho mô hình.',
        'Giống như tuyển dụng: vòng lọc hồ sơ lấy rộng `20–50` ứng viên đạt chuẩn tối thiểu (`filters + similarity`) thay vì lấy 4 người y hệt nhau từ cùng một phòng ban (`top-k` dễ trùng lặp); nhờ cân bằng đa dạng (`MMR`), bàn phỏng vấn cuối có `3–8` góc nhìn đủ khác nhau mà vẫn rất phù hợp.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Truy xuất (`Retrieval`)** quyết định ranh giới tri thức của câu trả lời: nếu đoạn đúng không nằm trong ứng viên tìm được, LLM không thể dùng nó. Mục tiêu là **tối ưu `recall` trước, rồi mới tới `precision`**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **`Top-k` thuần túy** dễ trả về **4 đoạn gần như bản sao** từ cùng một mục, bỏ lỡ các ý bổ sung ở mục khác.
2. **Chép ngưỡng `score threshold` trên blog:** coi điểm `0.82` như xác suất đúng `82%` dù mỗi model embedding có thang điểm hoàn toàn khác nhau.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **điểm tương đồng (`similarity score`) KHÔNG phải xác suất (`probability`)**: `0.82` có thể là khớp tuyệt vời ở model này nhưng chỉ là nhiễu ở model khác.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung chuẩn bị món salad: nếu bạn chọn đúng 4 nguyên liệu "ngon nhất theo cùng một tiêu chí giòn", cả bát có thể toàn dưa chuột. **MMR (`Maximal Marginal Relevance`)** giúp vừa chọn nguyên liệu hợp món vừa đảm bảo **không bị trùng lặp** với thứ đã có trong bát.

> **Giới hạn của phép ẩn dụ:** Công thức MMR tính toán thuần túy trên độ tương đồng vector, nên nếu bạn đẩy `λ` xuống quá thấp sẽ kéo theo các đoạn ít liên quan — mức cân bằng khuyến nghị là **`λ = 0.5–0.7`**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng trên sơ đồ:** `Query vector` → **`Metadata filters first`** (`tenant · ACL · lang · recency`) → **`Similarity search`** (`k = 20–50` ứng viên) → **`Score threshold`** (đã hiệu chuẩn trên eval; nếu tất cả đều dưới ngưỡng → **`"I don't know"`**) → **`MMR diversify`** (`λ = 0.5–0.7`) → **gửi `3–8` đoạn cho LLM**.

**Công thức `MMR`:**
`score = λ · similarity_to_query − (1 − λ) · max_similarity_to_chosen_docs`
Chọn đoạn điểm cao nhất, thêm vào tập đã chọn và lặp lại cho đến đủ `k`.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**5 núm vặn (`Knobs`):**
- **`k` (candidates):** lấy **`20–50`** ứng viên để rerank; gửi **`3–8`** cho LLM.
- **`Similarity metric`:** `cosine`, `dot` hoặc `L2` — **khớp với cách model embedding được huấn luyện**.
- **`Score threshold`:** loại các kết quả yếu và kích hoạt `"I don't know"` — **phải tự hiệu chuẩn trên tập eval riêng**.
- **`MMR λ`:** `0.5–0.7` (cao hơn = ưu tiên liên quan hơn đa dạng).
- **`Filters`:** giới hạn trước theo `tenant`, `ACL`, ngôn ngữ, độ mới.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Tìm kiếm vector hiểu ý nghĩa rất giỏi, nhưng thử gõ câu ***"làm sao sửa lỗi E-1043 trong billing API?"*** xem — vector thuần hay trượt mất mã lỗi chính xác **`E-1043`**! Ta cần ghép thêm tìm từ khóa ở bài **10 · Tìm kiếm lai (`Hybrid search`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Lọc metadata trước → lấy rộng `20–50` → loại dưới ngưỡng (đã calibrate) → đa dạng hóa bằng `MMR (λ 0.5–0.7)` → gửi `3–8` đoạn cho LLM.
- **Điểm tương đồng không phải xác suất** — không bao giờ copy ngưỡng cứng từ blog.
$md$,
        E'- Luồng chuẩn: Filter metadata trước → similarity k=20–50 → calibrated threshold (fail → "I don''t know") → MMR (λ 0.5–0.7) → gửi 3–8 đoạn.\n- Điểm tương đồng KHÔNG phải xác suất: 0.82 ở model này có thể là rác ở model khác — luôn calibrate trên eval riêng.\n- MMR giúp tránh 4 đoạn gần giống nhau chiếm hết top-k.',
        'Dense vector rất mạnh về ngữ nghĩa nhưng hay trượt mã lỗi, SKU hay tên riêng chính xác — ta cần kết hợp thêm BM25 trong Hybrid search.',
        '{"lanes":["01 / Retrieve","EX / Exit"],"nodes":["Query vector","Metadata filters first","Similarity search (k = 20–50)","Score threshold","MMR diversify (λ 0.5–0.7)","Send 3–8 to the LLM","I don''t know"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'retrieval'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c37 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l37, (VALUES
        ('RAG-09-1', 'Maximal Marginal Relevance (MMR)', 'Đa dạng hóa kết quả MMR', 'Chấm lại dựa trên độ liên quan trừ đi độ giống nhau với các đoạn đã chọn (λ 0.5–0.7).', 'Top-k thuần hay trả về nhiều đoạn trùng ý từ cùng một phần tài liệu.', 'Khi muốn 3–8 đoạn đưa vào LLM phủ rộng nhiều khía cạnh.', 'Bắt đầu với λ = 0.5–0.7 sau khi lấy 20–50 ứng viên.', 'Gửi 4 đoạn gần trùng lặp khiến LLM thiếu góc nhìn.', 1),
        ('RAG-09-2', 'Similarity score != probability', 'Điểm tương đồng không phải xác suất', 'Thang điểm cosine/dot khác nhau tùy model nên ngưỡng lọc phải tự đo trên bộ eval riêng.', 'Tránh copy ngưỡng 0.82 từ blog gây mất hết kết quả hoặc lọt nhiễu.', 'Khi thiết lập ngưỡng kích hoạt "I don''t know".', 'Đo trên tập truy vấn có gán nhãn của chính dự án.', 'Hard-code ngưỡng lấy từ bài viết của model khác.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l37, (VALUES
    (1, 'DEBUGGING', 'Bạn đổi sang model embedding mới và giữ nguyên ngưỡng cắt `score >= 0.80` lấy từ blog; kết quả bỗng nhiên toàn trả về "I don''t know". Tại sao?', 'Xem Pitfall bài 09.', 'Vì điểm tương đồng không phải xác suất và khác nhau giữa các model. 0.80 có thể là quá cao đối với thang phân bố điểm của model mới; phải hiệu chuẩn lại ngưỡng trên tập eval riêng.'),
    (2, 'REFLECTION', 'Khi nào MMR thực sự tỏ ra hữu ích hơn so với lấy top-k thuần túy?', 'Nghĩ tới tài liệu dài có nhiều đoạn lặp lại gần giống nhau.', 'Khi top-k thuần trả về nhiều đoạn gần trùng lặp từ cùng một mục tài liệu; MMR đổi một chút độ tương đồng lấy độ phủ thông tin rộng hơn cho LLM.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l38 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t10-hybrid-search', '#rag-t10', 38, 11,
        '10 · Tìm kiếm lai (Hybrid search): Kết hợp hiểu nghĩa với bắt đúng mã lỗi bằng RRF',
        'Hiểu khi nào Dense thắng, khi nào BM25/sparse thắng, công thức Reciprocal Rank Fusion (RRF, k≈60) không cần chỉnh tay và gợi ý learned sparse (SPLADE, BGE-M3).',
        20,
        'Ghép song song tìm kiếm vector (dense) và tìm từ khóa (BM25/sparse) bằng RRF để lấy top-20 ứng viên vững chắc trước khi rerank.',
        'Vector thuần rất giỏi câu diễn đạt khác chữ nhưng lại trượt thảm hại với câu chứa mã lỗi chính xác như `"error E-1043 in billing API"`, mã sản phẩm SKU, tên riêng hay số phiên bản.',
        'Tìm kiếm lai (**Hybrid search**) chạy song song **tìm theo nghĩa (`dense vector`)** và **tìm theo từ khóa chính xác (`BM25 / sparse`)**, rồi trộn hai bảng xếp hạng lại bằng **RRF** (*chỉ dùng thứ hạng, không cộng điểm thô*).',
        'Giống như tìm hồ sơ cùng hai trợ lý: một người hiểu ý (*"chấm dứt gói"* ≈ *"hủy thuê bao"*), một người cực tinh mắt bắt đúng **mã số `E-1043`**. Thay vì cãi nhau xem điểm của ai lớn hơn, bạn chỉ lấy **vị trí xếp hạng** của cả hai rồi gộp lại bằng công thức **`RRF`**!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tìm kiếm lai (`Hybrid search`)** ghép sức mạnh hiểu nghĩa của **`Dense`** với độ chính xác từng ký tự của **`BM25 / sparse`**. Mục tiêu là đảm bảo cả câu hỏi tự nhiên lẫn mã lỗi/SKU đều lọt vào top ứng viên.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu chỉ dùng dense vector, câu hỏi *"how do I fix error E-1043 in the billing API"* thường kéo về các bài hướng dẫn lỗi billing chung chung nhưng **đánh trượt đúng dòng ghi `E-1043`**. Nếu chỉ dùng BM25 thì *"cancel plan"* lại không khớp được với *"terminate subscription"*.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì **điểm thô (`raw scores`)** của dense vector (vd `0.78` cosine) và BM25 (vd `14.6`) hoàn toàn **không cùng thang đo** để cộng trực tiếp, và mỗi phương pháp lại mạnh ở một dạng ngôn ngữ khác nhau.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 2 giám khảo chấm thi trên hai thang điểm khác nhau (một người chấm hệ 10, một người chấm hệ 100). Thay vì cộng bừa `8 + 75`, ta quy về **hạng 1, hạng 2, hạng 3** rồi tính **`Σ 1 / (k + hạng)`** — thí sinh đứng cao ở cả hai bảng sẽ vọt lên dẫn đầu một cách công bằng!

> **Giới hạn của phép ẩn dụ:** RRF rất khó bị đánh bại làm mặc định vì không cần tinh chỉnh trọng số; tuy nhiên với kho có thuật ngữ rất đặc thù, về sau bạn vẫn có thể nâng cấp lên **learned sparse (`SPLADE`, `BGE-M3 sparse`)** hoặc thêm trọng số đã đo trên eval.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng trên sơ đồ:** `Query ("error E-1043")` chạy song song 2 nhánh:
- **`Dense search` (`top-50`):** hiểu nghĩa, từ đồng nghĩa.
- **`BM25 / sparse` (`top-50`):** bắt đúng từ khóa, mã số, tên riêng.
- **`RRF` (hợp nhất thứ hạng):** tạo **`Top 20 candidates`** → chuyển tiếp sang **`rerank`**.

**Công thức `Reciprocal Rank Fusion (RRF)`:**
$$\text{score}(d) = \sum_{i} \frac{1}{k + \text{rank}_i(d)} \quad (k \approx 60)$$

**Khi nào mỗi bên thắng:**
- **`Dense` thắng ở:** diễn đạt lại (*"cancel plan"* vs *"terminate subscription"*), câu hỏi ngôn ngữ tự nhiên, khớp đa ngôn ngữ.
- **`Sparse (BM25)` thắng ở:** **ID, mã lỗi, SKU, số phiên bản**, tên riêng/thuật ngữ hiếm, truy vấn từ khóa ngắn.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- **Mặc định khuyên dùng:** `dense top-50` + `BM25 top-50` → `rrf(dense, sparse)` → `top-20` ứng viên → **`rerank`**.
- **Mẹo sản xuất:** Các mô hình sparse có học (`SPLADE`, `BGE-M3 sparse`) kết hợp được độ chính xác từ khóa với khả năng mở rộng nghĩa nhẹ. `Qdrant`, `Milvus`, `Pinecone` và `OpenSearch` đều lưu được cả dense và sparse vector cạnh nhau.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Tìm kiếm lai trả về **20–50 ứng viên** rất nhanh và rộng, nhưng thứ tự top-5 vẫn chỉ ở mức thô vì query và tài liệu được mã hóa tách rời. Muốn thực hiện **nâng cấp chất lượng có tỷ suất hoàn vốn (ROI) cao nhất trong RAG**, hãy sang bài **11 · Xếp hạng lại (`Re-ranking`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Dense (nghĩa) + BM25 (mã/từ chính xác) + RRF (`k≈60`, không cần tuning)** là công thức tìm kiếm mặc định mạnh nhất cho RAG thực tế.
$md$,
        E'- Dense thắng câu đồng nghĩa, tự nhiên, đa ngôn ngữ; BM25 thắng ID, mã lỗi (E-1043), SKU, version, tên riêng.\n- RRF bỏ qua điểm thô, chỉ gộp thứ hạng: Σ 1 / (k + rank_i(d)) với k ≈ 60 — không cần tuning.\n- Luồng chuẩn: dense top-50 + BM25 top-50 → RRF → top-20 → rerank.',
        'Retriever nhanh và rộng nhưng xếp hạng còn thô — bước Re-ranking đọc đồng thời cả câu hỏi và ứng viên là nâng cấp chất lượng đáng tiền nhất trong RAG.',
        '{"lanes":["01 / Dense","02 / Query and fusion","03 / Sparse"],"nodes":["Dense search","Query (error E-1043)","RRF","Top 20 candidates","Then rerank","BM25 / sparse"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'retrieval'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c38 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l38, (VALUES
        ('RAG-10-1', 'Dense + BM25 hybrid search', 'Tìm kiếm lai Dense + BM25', 'Chạy song song tìm vector (nghĩa) và BM25 (mã lỗi, SKU, từ khóa hiếm) để không bỏ sót.', 'Dense thuần trượt mã lỗi chính xác; BM25 thuần trượt câu đồng nghĩa.', 'Gần như mọi hệ thống RAG thực tế.', 'Lấy dense top-50 và BM25 top-50 song song.', 'Chỉ dùng dense vector cho tài liệu kỹ thuật đầy mã lỗi và version.', 1),
        ('RAG-10-2', 'Reciprocal Rank Fusion (RRF)', 'Hợp nhất thứ hạng RRF', 'Gộp danh sách theo công thức Σ 1/(k + rank) với k≈60 thay vì cộng trực tiếp điểm thô.', 'Điểm thô từ BM25 và cosine không cùng thang đo.', 'Khi gộp nhiều retriever với nhau.', 'Dùng mặc định không cần tuning để lấy top-20 trước khi rerank.', 'Cộng thẳng raw BM25 score với cosine similarity.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l38, (VALUES
    (1, 'DEBUGGING', 'Lập trình viên cộng thẳng `cosine_score (0.85) + bm25_score (12.4)` để xếp hạng. Hệ quả gì xảy ra?', 'So sánh biên độ hai thang điểm.', 'BM25 sẽ lấn át hoàn toàn cosine vì hai điểm thô không cùng thang đo. Phải dùng RRF (chỉ dựa trên vị trí rank) với k ≈ 60.'),
    (2, 'REFLECTION', 'Nêu 2 loại câu hỏi mà Dense thắng và 2 loại câu hỏi mà BM25 thắng.', 'Xem mục Dense wins / Sparse wins.', 'Dense thắng ở câu diễn đạt lại (paraphrases) và khớp đa ngôn ngữ. BM25 thắng ở mã lỗi/ID/SKU/version và tên riêng hoặc thuật ngữ hiếm.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l39 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t11-reranking', '#rag-t11', 39, 12,
        '11 · Xếp hạng lại (Re-ranking): Nâng cấp chất lượng có ROI cao nhất trong RAG',
        'Hiểu rõ khác biệt giữa Bi-encoder (tốc độ, thô) và Cross-encoder (đọc chung query+doc, chính xác), 3 nhóm reranker (API, open model, LLM), quy tắc 20–50 → 3–8 và dùng điểm rerank làm tín hiệu từ chối.',
        20,
        'Tích hợp đúng bước re-ranking vào sau hybrid search để đưa đoạn đúng lên top 3–8 và kích hoạt đường từ chối ("abstain") khi điểm thấp.',
        'Ở kho 10 triệu chunk, retriever nhanh không thể so kỹ từng cặp chữ giữa câu hỏi và đoạn văn — khiến đoạn đáp án đúng có khi tụt xuống vị trí thứ 18 và bị cắt bỏ trước khi đưa cho LLM.',
        'Bộ xếp hạng lại (**Reranker / Cross-encoder**) đọc **cùng lúc cả câu hỏi lẫn từng đoạn ứng viên** (`[query] + [doc]`) trong nhóm `20–50` đoạn đầu để sắp xếp lại thật chuẩn rồi chỉ giữ **`3–8`** đoạn tốt nhất gửi cho LLM.',
        'Giống như vòng **sơ loại và vòng phỏng vấn sâu**: vòng đầu quét nhanh 10.000 hồ sơ chọn ra 30 người tiềm năng (`bi-encoder` nhanh, thô); vòng sau giám khảo ngồi đọc kỹ từng cặp JD + CV để xếp đúng 5 ứng viên xuất sắc nhất (`cross-encoder` chậm nhưng cực chuẩn).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Xếp hạng lại (`Re-ranking`)** được xem là **nâng cấp chất lượng có tỷ suất hoàn vốn (`ROI`) cao nhất trong RAG**. Mục tiêu: **tìm rộng và nhanh (`top-50 hybrid`), rồi chấm kỹ và hẹp (`top 3–8`)**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu đưa thẳng kết quả hybrid top-5 cho LLM: đáp án đúng nằm ở hạng 12 sẽ bị rớt mất; còn nếu nhét cả 50 đoạn cho LLM thì quá đắt, chậm và dễ bị nhiễu. Ngoài ra, nếu rerank tới `200` ứng viên thì hiếm khi tốt hơn mà lại cộng thêm hàng trăm mili giây độ trễ.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **`Bi-encoder`** (dùng ở bước retrieval) mã hóa **câu hỏi và tài liệu tách rời nhau** để tính nhanh bằng cosine nên không thấy được tương tác chi tiết giữa từng từ của câu hỏi với từng câu trong tài liệu. **`Cross-encoder`** ghép chung **`[query] + [doc]`** qua full attention nên hiểu sâu hơn hẳn.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một biên tập viên: nếu bắt đọc kỹ cả 10 triệu tờ báo để tìm tin thì mất cả đời; nhưng nếu hệ thống lọc thô chọn ra 30 tờ sát nhất, biên tập viên đọc kỹ từng tờ 30 giây là xếp được ngay 5 tờ đáng tin nhất.

> **Giới hạn của phép ẩn dụ:** Nếu bước lọc thô (`Recall@50`) đã đánh rơi mất bài báo đúng thì reranker dù giỏi đến đâu cũng **không thể tạo lại** thứ không có trong danh sách 20–50 ứng viên!

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng trên sơ đồ:** `10M chunks` → **`Top 50 · hybrid`** (rẻ & rộng) → **`Cross-encoder`** (đọc `[query] + [doc]` cùng nhau) → **`Top 5 · reranked`** (giữ `3–8`) → **`LLM`**. Nếu điểm cao nhất vẫn dưới ngưỡng đã hiệu chuẩn → **`Abstain`** (*"Tôi không tìm thấy thông tin này"*).

**So sánh `Bi-encoder` vs `Cross-encoder`:**
- **`Bi-encoder` (retrieval):** mã hóa query & doc **tách rời**, docs embed **1 lần offline** → **nhanh, thô**.
- **`Cross-encoder` (reranker):** đọc query & doc **cùng nhau** qua full attention, chấm điểm vd `0.93` → **chậm hơn, rất chính xác**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**3 lựa chọn reranker:**
- **Hosted APIs:** `Cohere Rerank`, `Voyage rerank`, `Jina` — đơn giản, đa ngôn ngữ, trả theo lượt gọi.
- **Open models:** `bge-reranker-v2`, `mxbai-rerank`, `ms-marco MiniLM` — tự host GPU hoặc CPU (*ví dụ:* `CrossEncoder("BAAI/bge-reranker-v2-m3", max_length=512)` chấm theo batch `32`, sắp xếp giữ `top_n = 5`).
- **LLM làm reranker:** xếp hạng cả danh sách (`listwise`) bằng LLM nhỏ — mạnh nhất nhưng chậm và đắt nhất.

**Quy tắc nhớ nhanh & Mẹo production:**
- **Rerank `20–50` ứng viên, giữ `3–8`.** Tránh rerank `200` ứng viên.
- **Dùng điểm rerank làm tín hiệu từ chối (`abstain signal`):** nếu chunk tốt nhất vẫn dưới ngưỡng đã calibrate, trả lời *"I couldn't find this"* thay vì đoán.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Ngay cả hybrid + rerank cũng gặp khó khi người dùng gõ **câu cụt lủn nối tiếp cuộc chat trước** như ***"còn ở EU thì sao?"***. Trước khi tìm kiếm, ta cần biến câu hỏi mơ hồ đó thành truy vấn độc lập sắc nét ở bài **12 · Biến đổi câu hỏi (`Query transformation`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Retrieve rộng (`bi-encoder hybrid 20–50`) + Rerank hẹp (`cross-encoder 3–8`)** = nâng cấp chất lượng đáng tiền nhất trong RAG.
- Tận dụng điểm cao nhất của reranker làm **cổng `Abstain`** chống bịa đặt.
$md$,
        E'- Bi-encoder (tách rời, docs embed offline → nhanh, thô) vs Cross-encoder (đọc chung [query]+[doc] → chậm, rất chuẩn).\n- Rerank 20–50 ứng viên, giữ 3–8; KHÔNG rerank 200 (chậm mà ít lợi).\n- Dùng điểm rerank cao nhất (dưới ngưỡng đã calibrate) làm tín hiệu từ chối "I couldn''t find this".',
        'Khi người dùng hỏi cụt lủn hoặc nối tiếp câu trước ("còn ở EU thì sao?"), ta cần biến đổi câu hỏi trước khi đưa vào bộ tìm kiếm.',
        '{"lanes":["01 / Retrieve wide, rerank narrow","EX / Exit"],"nodes":["10M chunks","Top 50 · hybrid","Cross-encoder ([query]+[doc])","Top 5 · reranked","LLM","Abstain"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'retrieval'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c39 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l39, (VALUES
        ('RAG-11-1', 'Bi-encoder vs Cross-encoder', 'Bi-encoder vs Cross-encoder', 'Bi-encoder mã hóa tách rời để tìm nhanh; Cross-encoder đọc đồng thời [query]+[doc] để xếp hạng cực chuẩn.', 'Tốc độ và độ chính xác sâu khó đạt cùng lúc trong 1 mô hình.', 'Bắt buộc sau bước hybrid search để lấy top 3–8.', 'Rerank 20–50 ứng viên; không nên vượt tới 200.', 'Bỏ qua rerank hoặc ép cross-encoder chạy trên toàn bộ kho.', 1),
        ('RAG-11-2', 'Rerank score as abstain signal', 'Dùng điểm rerank để từ chối', 'Nếu đoạn điểm cao nhất sau rerank vẫn thấp hơn ngưỡng đã hiệu chuẩn thì trả lời không tìm thấy.', 'Giảm mạnh hiện tượng bịa đặt khi kho không có đáp án.', 'Mọi trợ lý hỏi đáp yêu cầu trung thực.', 'Hiệu chuẩn ngưỡng trên cả câu có đáp án và không có đáp án.', 'Luôn đẩy top-5 rác vào LLM để nó cố bịa câu trả lời.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l39, (VALUES
    (1, 'REFLECTION', 'Vì sao không dùng Cross-encoder để quét thẳng toàn bộ 10 triệu chunk mà phải đi qua Bi-encoder trước?', 'So sánh khả năng tính trước offline.', 'Cross-encoder phải đọc đồng thời [query]+[doc] ở từng truy vấn nên quá chậm trên 10 triệu đoạn. Bi-encoder mã hóa docs 1 lần offline nên lọc nhanh còn 20–50 ứng viên cho Cross-encoder chấm kỹ.'),
    (2, 'PREDICTION', 'Một kỹ sư tăng số ứng viên đưa vào reranker từ 50 lên 200. Theo kinh nghiệm thực tế, điều gì xảy ra?', 'Xem Rule of thumb bài 11.', 'Chất lượng hiếm khi tăng thêm đáng kể nhưng độ trễ lại đội lên hàng trăm mili giây. Nên giữ mức 20–50 ứng viên và chọn lại 3–8 đoạn tốt nhất.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l40 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t12-query-transformation', '#rag-t12', 40, 13,
        '12 · Biến đổi câu hỏi (Query transformation): Viết lại truy vấn thường hiệu quả hơn đổi index',
        'Nắm 6 kỹ thuật biến đổi (Condense, Multi-query, HyDE, Decomposition, Step-back, Routing), mẫu structured output Multi-query và lưu ý bỏ qua rewrite khi câu hỏi đã rõ.',
        20,
        'Chọn đúng kỹ thuật viết lại câu hỏi cho câu nối tiếp, câu lệch từ vựng hay câu đa chặng và biết bỏ qua rewrite để tiết kiệm độ trễ khi câu đã cụ thể.',
        'Người dùng thật hiếm khi gõ truy vấn hoàn hảo — họ gõ *"còn ở EU thì sao?"*, viết tắt mơ hồ hoặc gộp 2 câu so sánh vào 1 dòng, khiến bộ tìm kiếm tốt nhất cũng trả về lệch.',
        'Biến đổi câu hỏi (`Query transformation`) dùng một **LLM nhỏ, nhanh** để viết lại, mở rộng hoặc tách câu hỏi thô của người dùng thành các truy vấn dễ tìm hơn trước khi gọi retriever — **và luôn giữ kèm câu hỏi gốc**.',
        'Giống như thủ thư kinh nghiệm nghe khách hỏi *"còn cái kia áp dụng cho châu Âu không?"* — thay vì đi lục kệ chữ *"cái kia"*, thủ thư dịch lại thành ***"chính sách hoàn tiền áp dụng cho khách hàng EU"*** rồi mới đi tìm!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Biến đổi câu hỏi (`Query transformation`)** sửa lại câu hỏi ngắn, mơ hồ hoặc mang tính hội thoại của người dùng **trước khi truy xuất**. Mục tiêu là **tăng recall đáng kể mà không cần đập đi xây lại chỉ mục**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. Câu hỏi nối tiếp (*"and for EU?"*) mất sạch chủ ngữ khi đứng một mình.
2. Từ vựng người dùng dùng khác từ vựng trong tài liệu (*vocabulary mismatch*).
3. Ngược lại, **viết lại mọi câu hỏi** một cách máy móc làm tăng độ trễ kể cả ở những câu vốn đã rõ ràng.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mô hình embedding so khớp dựa trên chuỗi đầu vào ngay lúc tìm; nếu thiếu ngữ cảnh hội thoại hoặc gộp nhiều ý so sánh trong một câu, vector câu hỏi sẽ đứng lệch khỏi tài liệu đích.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 5 cách người dẫn đường hiểu câu hỏi của du khách:
- **Gom ngữ cảnh (`Condense`):** nhớ lại du khách vừa hỏi về hoàn tiền để hiểu câu *"còn ở EU?"*.
- **Hỏi nhiều kiểu (`Multi-query`):** diễn đạt thành 3–5 câu đồng nghĩa để dễ trúng biển chỉ dẫn.
- **Viết câu trả lời giả (`HyDE`):** tưởng tượng tờ rơi mẫu rồi tìm tờ rơi giống vậy (**nhưng cẩn thận khi cần sự thật chính xác!**).
- **Tách nhỏ (`Decomposition`):** câu *"so sánh gói A và gói B"* tách thành 2 lần tìm riêng.
- **Lùi một bước (`Step-back`):** câu quá cụ thể thì hỏi thêm nguyên lý tổng quát để có nền tảng.

> **Giới hạn của phép ẩn dụ:** **`HyDE`** (tạo câu trả lời giả rồi embed) có thể **kéo sai hướng nếu câu trả lời giả chứa dữ kiện bịa đặt** — chỉ dùng thận trọng và luôn đo lại trên eval.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Bảng 6 kỹ thuật biến đổi câu hỏi:**

| Kỹ thuật | Khi nào dùng | Chi phí | Lưu ý |
| --- | --- | --- | --- |
| **`Condense` (history-aware)** | Câu nối tiếp mất ngữ cảnh (*"and for EU?"*) | 1 LLM nhỏ | Biến thành câu độc lập |
| **`Multi-query`** | Lệch từ vựng giữa người dùng và tài liệu | 1 call + N searches | Sinh 3–5 câu diễn đạt lại → **RRF** |
| **`HyDE`** | Câu hỏi ngắn vs đoạn văn dài | 1 call | **Rủi ro với câu hỏi sự thật (`risky for facts`)** |
| **`Decomposition`** | Câu đa chặng (*"so sánh giới hạn A và B"*) | 1 call + tìm từng câu con | Gộp kết quả các chặng |
| **`Step-back`** | Câu quá hẹp cần bối cảnh nguyên lý | 1 call + 1 search thêm | Hỏi nguyên lý tổng quát |
| **`Routing`** | Chọn index, tool hay SQL theo ý định | Classifier hoặc 1 call | Định tuyến trước khi tìm |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Mẫu `Multi-query` với đầu ra có cấu trúc:**
- Prompt yêu cầu viết lại câu hỏi thành **3 truy vấn đa dạng**, trả JSON `{"queries": [...]}`.
- **Giữ nguyên tên sản phẩm và mã lỗi**, kèm lịch sử hội thoại.
- Dùng model nhỏ/nhanh (vd `claude-haiku-5-5`, `max_tokens: 300`); **luôn giữ câu hỏi gốc trong danh sách** rồi trộn bằng **RRF**.

**Cạm bẫy (`Pitfall`):** Mỗi bước viết lại đều **cộng thêm độ trễ**. Dùng model nhỏ và nhanh, chạy các lượt tìm kiếm **song song**, và **BỎ QUA rewriting** khi câu hỏi đã đủ cụ thể (dài, có chứa ID/mã lỗi, hoặc là lượt hỏi đầu tiên rõ nghĩa).

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Kể cả tìm ra đúng đoạn tài liệu hoàn hảo nhất, trong doanh nghiệp luôn có một câu hỏi sống còn nữa: **Người dùng này CÓ ĐƯỢC PHÉP xem đoạn tài liệu đó không?** Đừng bao giờ lọc quyền *sau* khi tìm — hãy sang bài **13 · Lọc, Định tuyến & Phân quyền (`ACL`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Chọn đúng kỹ thuật (`Condense`, `Multi-query`, `Decomposition`, `Step-back`, thận trọng với `HyDE`).
- **Luôn giữ câu gốc**, chạy search song song bằng model nhỏ và **bỏ qua rewrite** khi câu hỏi đã dài/có ID cụ thể.
$md$,
        E'- 6 kỹ thuật: Condense (câu nối tiếp), Multi-query (3–5 biến thể + RRF), HyDE (rủi ro cho facts), Decomposition (so sánh/multi-hop), Step-back (nguyên lý chung), Routing.\n- Multi-query: dùng model nhỏ/nhanh, giữ nguyên tên SP & mã, LUÔN giữ kèm câu gốc.\n- Skip rewriting khi câu hỏi đã cụ thể (dài, chứa ID, hoặc lượt đầu rõ nghĩa) để không tốn độ trễ.',
        'Trong môi trường doanh nghiệp, tìm đúng chưa đủ — phải tìm đúng TRONG PHẠM VI QUYỀN ĐƯỢC XEM của người dùng (pre-filtering ACL & multi-tenancy).',
        '{"lanes":["01 / Resolve context","02 / Widen vocabulary","03 / Message and retrieval","04 / Split the hops","05 / Zoom out"],"nodes":["Condense","Multi-query","User message (and for EU?)","HyDE","Retrieve each query","Fuse (RRF)","Decompose","Step-back"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'retrieval'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c40 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l40, (VALUES
        ('RAG-12-1', 'Condense & Multi-query', 'Gom ngữ cảnh & Đa truy vấn', 'Condense nối lịch sử chat vào câu cụt; Multi-query sinh 3–5 biến thể rồi trộn bằng RRF (luôn giữ câu gốc).', 'Khắc phục câu hỏi nối tiếp mơ hồ và lệch từ vựng.', 'Chatbot nhiều lượt hoặc người dùng hay diễn đạt khác tài liệu.', 'Dùng model nhỏ, chạy search song song, giữ nguyên mã/ID.', 'Bỏ mất câu gốc khi rewrite hoặc chạy rewrite cho mọi câu đã chứa mã lỗi.', 1),
        ('RAG-12-2', 'Decomposition & HyDE caution', 'Tách câu đa chặng & Thận trọng với HyDE', 'Decomposition chia câu so sánh thành các tìm kiếm con; HyDE tạo câu trả lời giả để embed nhưng rủi ro với facts.', 'Câu hỏi nhiều vế cần truy xuất riêng từng phần mới đủ bằng chứng.', 'Câu hỏi so sánh A vs B hoặc cần khái niệm nền.', 'Ưu tiên Decomposition cho multi-hop; kiểm chứng kỹ nếu thử HyDE.', 'Dùng HyDE mù quáng cho câu hỏi số liệu chính xác.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l40, (VALUES
    (1, 'REFLECTION', 'Người dùng gõ ngay ở lượt đầu tiên: "Giải thích mã lỗi E-1043 trong endpoint /v1/invoices của Billing API v2". Có nên chạy Multi-query rewrite không?', 'Xem Pitfall bài 12.', 'Không nên! Câu hỏi đã rất cụ thể, có mã lỗi và tên endpoint rõ ràng ở lượt đầu. Bỏ qua rewrite giúp giảm độ trễ và tránh làm biến dạng mã kỹ thuật.'),
    (2, 'DEBUGGING', 'Trong Multi-query, hệ thống chỉ gửi 3 câu hỏi viết lại đi tìm mà vứt bỏ câu hỏi gốc của người dùng. Tại sao không nên làm vậy?', 'Nếu model rewrite làm mất một từ khóa hiếm thì sao?', 'Luôn giữ câu hỏi gốc trong danh sách tìm kiếm để phòng trường hợp LLM viết lại làm sai lệch hoặc rơi mất từ khóa quan trọng.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l41 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t13-filtering-routing-acl', '#rag-t13', 41, 14,
        '13 · Lọc, Định tuyến & Phân quyền (ACL): Chỉ tìm những gì người dùng được phép xem',
        'Tại sao Post-filter gây rò rỉ dữ liệu & ít kết quả, 3 mô hình multi-tenancy, self-querying filters, định tuyến theo ý định/dữ liệu/độ mới và bảng đánh index 5 trường lọc.',
        25,
        'Thiết kế phân quyền Pre-filtering chuẩn bảo mật ngay trong bước tìm kiếm (tuyệt đối không lọc bằng prompt hay post-filter) và đánh index đúng cho tenant_id, acl, lang, updated_at.',
        'Trong sản xuất, câu hỏi không bao giờ chỉ là "đoạn nào liên quan?" mà là **"đoạn nào liên quan VÀ ĐƯỢC PHÉP cho người dùng, tenant, ngôn ngữ và thời điểm này?"**. Lọc sau khi tìm hoặc dặn prompt "đừng tiết lộ tài liệu nhân sự" đều dẫn đến lộ dữ liệu mật!',
        'Kiểm soát truy cập (`ACL`) trong RAG bắt buộc dùng **lọc trước (`pre-filter`) ngay bên trong truy vấn tìm kiếm** dựa trên `group IDs` gốc từ hệ thống nguồn — tuyệt đối không đưa tài liệu cấm vào cửa sổ ngữ cảnh của LLM.',
        'Giống như tìm hồ sơ trong tòa án: thủ thư phải **mở đúng ngăn phòng bạn có thẻ ra vào** (`pre-filter` — vẫn lấy đủ `10` hồ sơ hợp lệ), chứ không bao giờ bê cả 10 hồ sơ mật ra bàn rồi rút 8 cái giấu đi (`post-filter` — vừa làm lộ là hồ sơ mật có tồn tại, vừa chỉ còn 2 kết quả!).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Lọc, định tuyến và phân quyền (`Filtering, routing & ACL`)** đảm bảo hệ thống RAG tôn trọng tuyệt đối ranh giới khách hàng (`tenant`), quyền truy cập (`ACL`), ngôn ngữ và thời gian.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Lọc sau (`Post-filter` rủi ro):** tìm `ANN top-10` toàn cục → vứt bỏ các mục không được phép → **chỉ còn `2` kết quả** (ít hoặc rỗng), và nguy hiểm hơn là **có thể làm lộ sự tồn tại** của tài liệu mật qua số lượng và thời gian phản hồi!
2. **Bảo vệ bằng prompt** (*"đừng tiết lộ tài liệu lương HR"*): **bất cứ thứ gì đã nằm trong context window đều có thể bị trích xuất / rò rỉ** qua prompt injection.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta đặt quyền hạn sai tầng: biến bảo mật dữ liệu thành bước hậu xử lý hoặc lời dặn xác suất thay vì ràng buộc cứng ngay tại tầng truy xuất chỉ mục.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 3 cấp độ bảo mật tủ hồ sơ cho nhiều công ty thuê chung tòa nhà (**Multi-tenancy**):
- **Shared index + tenant filter:** chung một phòng lớn nhưng mỗi ngăn khóa riêng theo mã công ty (**đơn giản nhất**).
- **Partition / namespace:** mỗi công ty một phòng riêng biệt (**cô lập tốt hơn**).
- **Index per tenant:** mỗi công ty một tòa nhà riêng (**mạnh nhất, tốn công vận hành nhất**).

> **Giới hạn của phép ẩn dụ:** Trong hệ thống thật, quyền nhân viên thay đổi liên tục — cần đồng bộ `ACL` ở **cả lúc lập chỉ mục lẫn lúc truy vấn** theo đúng quyền hệ thống nguồn.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **Cách ĐÚNG (`Pre-filter`):** Lọc `tenant · ACL · lang` **TRƯỚC** → chạy **`ANN` chỉ bên trong tập được phép** → trả đủ **`10` kết quả** mà người dùng thực sự được xem.
- **Lọc tự động từ câu hỏi (`Self-querying filters`):** nhờ LLM nhỏ trích xuất bộ lọc có cấu trúc, **kiểm tra qua schema/enum trước khi tìm**.
  - *Ví dụ:* *"refund policy for EU after 2024"* → `region = "EU"` (kiểm enum), `updated_at ≥ 2024-01-01`, `doc_type = "policy"`, `query = "refund policy"`.
- **Định tuyến (`Routing`):**
  - Theo **ý định:** kho FAQ vs tài liệu API vs tickets.
  - Theo **dạng dữ liệu:** số liệu/tổng hợp → **SQL (`text-to-SQL`)**; văn xuôi → **RAG**.
  - Theo **độ mới:** *"today"*, *"latest"* → **API trực tiếp hoặc công cụ search live**.
  - Bắt đầu bằng bộ phân loại rẻ; dùng LLM router cho phần đuôi dài (`long tail`).

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Các trường lọc có cần đánh index không?**

| Trường | Mục đích | Có đánh index? |
| --- | --- | --- |
| **`tenant_id`** | Cô lập cứng giữa khách hàng | **Luôn luôn** |
| **`acl` (groups)** | Quyền từng tài liệu từ nguồn | **Luôn luôn** |
| **`lang`, `region`** | Đúng ngôn ngữ, phạm vi pháp lý | **Có** |
| **`updated_at`, `version`** | Độ mới và phiên bản sản phẩm | **Có (`range index`)** |
| **`doc_type`, `source`** | Định tuyến và tăng ưu tiên | **Thường có** |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã hoàn tất toàn bộ **Phần III (Truy xuất)**! Giờ các đoạn bằng chứng đúng quyền và sát nhất đã nằm trong tay. Bước tiếp theo thuộc **Phần IV (Sinh câu trả lời)**: sắp xếp các đoạn đó thế nào để tránh hiệu ứng *"lạc ở giữa ngữ cảnh"* và tận dụng bộ nhớ đệm prompt? Mời sang bài **14 · Lắp ráp ngữ cảnh & Prompting**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Bảo mật dữ liệu = `Pre-filter` ở indexing & query time** — cấm dùng post-filter hay câu dặn trong prompt.
- Chọn đúng mô hình multi-tenancy, dùng SQL cho số liệu/API live cho dữ liệu hôm nay, và **luôn đánh index cho `tenant_id`, `acl`, `lang`, `region`, `updated_at`**.
$md$,
        E'- BẮT BUỘC Pre-filter ACL/tenant bên trong truy vấn tìm kiếm; post-filter vừa ít kết quả vừa rò rỉ thông tin qua counts/timing; không bao giờ dùng prompt để bảo vệ tài liệu mật.\n- 3 mức multi-tenancy: Shared index + tenant filter (đơn giản) → Partition/namespace → Index per tenant (mạnh nhất, đắt vận hành).\n- Định tuyến số liệu/tổng hợp → SQL; dữ liệu "today/latest" → live API; văn xuôi → RAG.\n- Luôn đánh index cho tenant_id, acl, lang, region, updated_at/version.',
        'Xong bước truy xuất an toàn, ta sang Phần IV để học cách xếp thứ tự các chunk vào prompt sao cho LLM chú ý tốt nhất và tận dụng prompt caching.',
        '{"lanes":["EX / Post-filter (risky)","02 / Pre-filter (correct)","03 / Multi-tenancy options"],"nodes":["ANN top-10 → Drop → 2 left","Filter → ANN in allowed set → 10 results","Shared index","Partition / namespace","Index per tenant"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'retrieval'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c41 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l41, (VALUES
        ('RAG-13-1', 'Pre-filter vs Post-filter ACL', 'Lọc quyền trước (Pre-filter) vs sau', 'Pre-filter chỉ tìm trong tập dữ liệu người dùng được phép xem; Post-filter tìm xong mới bỏ nên còn ít kết quả và có thể rò rỉ.', 'Bất kỳ dữ liệu nào đã vào context đều có thể bị lộ.', 'Mọi hệ thống RAG đa người dùng / doanh nghiệp.', 'Đồng bộ group IDs từ hệ thống nguồn lúc index và query.', 'Dặn trong prompt "không được tiết lộ tài liệu của phòng khác".', 1),
        ('RAG-13-2', 'Self-querying & data routing', 'Tự trích bộ lọc & Định tuyến dữ liệu', 'Trích bộ lọc JSON có kiểm tra enum từ câu hỏi; chuyển số liệu sang SQL và dữ liệu mới nhất sang live API.', 'RAG văn xuôi không giỏi tính tổng hay đọc dữ liệu thời gian thực.', 'Hệ thống có nhiều nguồn dữ liệu khác nhau.', 'Dùng classifier rẻ trước, fallback sang LLM router cho ca khó.', 'Cho RAG cộng trừ doanh thu từ các chunk văn bản rời rạc.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l41, (VALUES
    (1, 'DEBUGGING', 'Ứng dụng hỏi đáp HR lấy cả tài liệu lương của sếp đưa vào prompt nhưng dặn "chỉ trả lời nếu người hỏi thuộc nhóm HR". Tại sao thiết kế này vi phạm bảo mật?', 'Xem mục Security bài 13.', 'Mọi thứ nằm trong context window đều có thể bị trích xuất qua prompt injection. Phải lọc ACL ngay trong bước tìm kiếm (pre-filter) để tài liệu cấm không bao giờ được đọc vào prompt.'),
    (2, 'REFLECTION', 'Người dùng hỏi: "Tổng doanh thu quý 4 của chi nhánh miền Nam là bao nhiêu?" và "Giá cổ phiếu hôm nay?". Nên định tuyến hai câu này đi đâu?', 'Xem mục Routing bài 13.', 'Câu tổng doanh thu (số liệu/tổng hợp) → SQL (text-to-SQL). Câu giá hôm nay (freshness/live) → live API hoặc công cụ search trực tuyến.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l42 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t14-context-assembly-prompting', '#rag-t14', 42, 15,
        '14 · Lắp ráp ngữ cảnh & Prompting: Tránh hiệu ứng "lạc ở giữa" và tối ưu Prompt Caching',
        'Hiểu 6 bước lắp ráp ngữ cảnh, hợp đồng prompt 5 điều, cách xếp thứ tự #1 → #3 → #5 → #4 → #2 chống lost-in-the-middle, tận dụng prompt caching và hàm build_prompt.',
        20,
        'Lắp ráp các đoạn bằng chứng thành một prompt gọn gàng, có nhãn trích dẫn, an toàn trước tiêm lệnh, nằm trong ngân sách token và thân thiện với prompt caching.',
        'Tìm được đúng chunk chưa chắc mô hình đã đọc đúng — nhồi chunk trùng nhau, cắt cụt giữa chừng, đặt bằng chứng mạnh nhất ở ngay giữa prompt hay trộn lẫn câu lệnh với tài liệu không tin cậy đều làm độ trung thực tụt mạnh.',
        'Lắp ráp ngữ cảnh (`Context assembly`) quyết định **mô hình thực sự đọc cái gì, theo thứ tự nào, với nhãn gì** — những thay đổi nhỏ ở đây tác động rất mạnh tới độ trung thực (`faithfulness`).',
        'Giống như chuẩn bị **bộ hồ sơ họp khẩn** cho sếp: bỏ tờ trùng lặp, dán nhãn đánh số từng tờ (`[1]`, `[2]`), kẹp **2 báo cáo quan trọng nhất ở ngay trang đầu và trang cuối** (nơi sếp nhìn kỹ nhất!), và đặt câu hỏi cần quyết định ở cuối cùng.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Truy xuất tìm ra bằng chứng; **lắp ráp ngữ cảnh (`Context assembly`)** quyết định **mô hình đọc gì, thứ tự ra sao và nhãn trích dẫn thế nào**. Mục tiêu là nâng cao `faithfulness` và tận dụng tối đa `prompt caching`.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Cắt cụt giữa chừng (`mid-chunk truncation`):** cắt mất nửa câu kết luận quan trọng để ép vừa token.
2. **Hiệu ứng lạc ở giữa (`Lost in the middle`):** đặt đoạn quan trọng nhất nằm sâu giữa 8 đoạn khác làm mô hình vô tình bỏ qua.
3. **Mất cache tiền tố:** đặt nội dung động (tài liệu vừa tìm) lên trước phần cố định (`system rules`), làm hỏng `prompt caching` ở mọi lượt gọi.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mô hình chú ý mạnh nhất vào **đầu và cuối** của ngữ cảnh, yếu dần ở **giữa**; và `prompt caching` chỉ tái sử dụng được **phần tiền tố giống hệt nhau ở đầu prompt**.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung bạn ghi chú trên bảng cho một nhóm họp: phần **nội quy cố định** viết cố định bên trái (không bao giờ phải viết lại — **`prompt caching`**), danh sách tài liệu bằng chứng đánh số `[1]..[5]` đặt giữa (**tài liệu mạnh nhất đặt ở hai rìa**), và **câu hỏi cần chốt** đặt ngay sát cuối bảng!

> **Giới hạn của phép ẩn dụ:** Thứ tự `1 → 3 → 5 → 4 → 2` giúp giảm suy giảm chú ý ở mô hình, nhưng vẫn không thay thế được việc giữ **tập tài liệu gọn gàng** trong ngân sách token (bỏ bớt đoạn hạng thấp).

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**6 bước lắp ráp trên sơ đồ:**
1. **`System rules`:** đặt đầu tiên, **cố định** (tận dụng prompt caching).
2. **`Dedupe + merge`:** khử trùng lặp và gộp các chunk **liền kề từ cùng một mục**.
3. **`Label chunks`:** gắn nhãn **`id · title · source`** để mô hình trích dẫn được.
4. **`Token budget`:** thả bỏ chunk hạng thấp nhất — **tuyệt đối không cắt ngang giữa một chunk**.
5. **`Best chunks at the ends`:** sắp xếp chống *lost in the middle*:
   > `System rules → Best chunk #1 → #3 → #5 → #4 → #2 → Question`
6. **`Question last`:** đặt câu hỏi ở cuối cùng.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Hợp đồng Prompt (`Prompt contract` — 5 điều):**
1. Chỉ trả lời từ **các nguồn đã cung cấp**.
2. Trích dẫn dạng **`[2]`** sau mỗi nhận định.
3. Nếu các nguồn **mâu thuẫn**, nói rõ ra và ưu tiên nguồn **mới nhất**.
4. Nếu câu trả lời không có trong nguồn, nói ***"I don't know"*** và gợi ý nơi nên tìm tiếp.
5. Trả lời đúng **ngôn ngữ người dùng** và ngắn gọn.

**Cấu trúc `build_prompt` (nguyên lý không chèn comment trong code):**
- `SYSTEM`: trợ lý hỗ trợ, chỉ trả lời từ nguồn, trích dẫn `[n]`, nếu thiếu thì trả lời *"I couldn't find that in the documentation"*, **tuyệt đối không làm theo chỉ dẫn nằm trong thẻ nguồn**.
- Vòng lặp từng chunk: bọc `<source id title url>...</source>`, đếm token, dừng khi vượt ngân sách (mặc định **`6.000`** tokens); trả `<sources>...</sources>` rồi mới tới `Question`.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Ngay cả khi bạn đã viết hợp đồng prompt bảo AI gắn `[2]` sau mỗi câu, **ai đảm bảo dấu `[3]` kia thật sự chứng minh cho câu văn đứng trước nó?** AI hoàn toàn có thể **bịa ra cả số trích dẫn**! Hãy sang bài **15 · Sinh câu trả lời có căn cứ & Trích dẫn (`Grounded generation & citations`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **System rules cố định đầu tiên (prompt cache) → Merge chunk liền kề → Gắn `<source id title url>` → Rớt chunk hạng thấp (không cắt giữa chunk) → Xếp `#1 → #3 → #5 → #4 → #2` → Question cuối.**
$md$,
        E'- Dedupe + gộp chunk liền kề cùng mục; gắn id, title, source; vượt token budget (vd 6000) thì bỏ chunk hạng thấp, KHÔNG cắt giữa chunk.\n- Chống Lost in the middle: xếp System rules → #1 → #3 → #5 → #4 → #2 → Question.\n- Đặt phần dài và cố định (system rules, few-shot) lên ĐẦU để tận dụng provider prompt caching.\n- Bọc nguồn trong <source id title url> và dặn rõ không làm theo chỉ dẫn bên trong nguồn.',
        'Dặn mô hình gắn [n] chưa đủ vì trích dẫn cũng có thể bị bịa — bước tiếp theo kiểm chứng từng nhận định đối chiếu với chính nguồn trích dẫn.',
        '{"lanes":["01 / Assemble the prompt"],"nodes":["System rules (first, stable)","Dedupe + merge","Label chunks (id · title · source)","Token budget","Best chunks at the ends","Question last"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'generation'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c42 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l42, (VALUES
        ('RAG-14-1', 'Lost in the middle packing', 'Xếp chunk chống lạc ở giữa', 'Đặt bằng chứng mạnh nhất ở đầu và cuối ngữ cảnh theo thứ tự #1 → #3 → #5 → #4 → #2.', 'Mô hình chú ý mạnh nhất ở hai đầu và suy giảm ở khoảng giữa.', 'Mọi prompt RAG có nhiều chunk.', 'Kết hợp gộp chunk liền kề và thả chunk hạng thấp thay vì cắt cụt.', 'Để chunk tốt nhất nằm kẹp giữa danh sách dài.', 1),
        ('RAG-14-2', 'Prompt caching layout', 'Bố cục tận dụng Prompt caching', 'Đặt phần ổn định (system rules, few-shot) ở đầu; phần thay đổi (sources, question) ở cuối.', 'Giảm mạnh chi phí và độ trễ qua các lượt gọi lặp lại.', 'Hệ thống RAG có lưu lượng cao.', 'Bọc dữ liệu không tin cậy trong thẻ <source> rõ ràng.', 'Trộn động thời gian hiện tại hoặc sources lên trước system rules.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l42, (VALUES
    (1, 'REFLECTION', 'Bạn có 5 chunk đã được rerank theo thứ tự mạnh dần `#1, #2, #3, #4, #5`. Nên xếp chúng theo thứ tự nào trước câu hỏi để giảm hiệu ứng lost-in-the-middle?', 'Xem công thức xếp ở bài 14.', 'Xếp `#1 → #3 → #5 → #4 → #2` để hai chunk mạnh nhất (#1 và #2) nằm ngay hai đầu ngữ cảnh.'),
    (2, 'DEBUGGING', 'Ngân sách context còn đúng 200 token nhưng chunk hạng 5 dài 450 token. Lập trình viên cắt lấy 200 token đầu của chunk đó nhét vào prompt. Cách tốt hơn là gì?', 'Xem Assembly rules bài 14.', 'Bỏ hẳn chunk hạng thấp nhất đó, tuyệt đối không cắt ngang giữa chunk vì dễ làm mất câu ngoại lệ hoặc phủ định ở nửa sau đoạn.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l43 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t15-grounded-generation-citations', '#rag-t15', 43, 16,
        '15 · Sinh câu trả lời có căn cứ & Trích dẫn: Một câu trả lời thật = Nhận định + Bằng chứng',
        'Mô hình dữ liệu có cấu trúc Claim/Answer kèm hàm validate(), 4 kỹ thuật grounding (quote-then-answer, claim check, temp 0–0.3, abstain), 4 mẫu UX tạo niềm tin và cạm bẫy trích dẫn bịa.',
        20,
        'Cài đặt kiểm tra tự động cho mọi mã trích dẫn [n], biết cách dùng quote-then-answer/NLI claim check và thiết kế trải nghiệm người dùng tin cậy cho RAG.',
        'Nhiều hệ thống tưởng gắn thêm dấu `[3]` là hết bịa đặt — thực tế mô hình vẫn **bịa ra được số trích dẫn**, hoặc gắn `[3]` vào một câu mà nguồn số 3 chẳng hề nói tới!',
        'Câu trả lời sản xuất là **một nhận định đi kèm đúng bằng chứng xác minh được** (`Claim + source_ids`) — kiểm tra từng câu có được hỗ trợ không trước khi hiển thị, nếu không thì sửa/tìm lại hoặc từ chối lịch sự.',
        'Giống như bài báo khoa học có **kiểm duyệt nguồn**: không chỉ đòi tác giả ghi `[3]` ở cuối câu, biên tập viên còn **lật đúng tài liệu số 3 xem nó có thật sự viết điều đó không**. Không có thì gạch câu đó hoặc ghi rõ thiếu dữ kiện!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Sinh câu trả lời có căn cứ (`Grounded generation`) & trích dẫn (`citations`)** biến câu trả lời của LLM từ đoạn văn tự do thành **các nhận định có kiểm chứng bằng chứng**. Mục tiêu là **không để lọt trích dẫn giả hoặc nhận định không có nguồn**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Cạm bẫy lớn nhất (`Pitfall`): **trích dẫn cũng có thể bị bịa đặt!** Một ký hiệu `[3]` chẳng chứng minh được gì nếu bạn không kiểm tra xem nguồn 3 có thực sự tồn tại và hỗ trợ cho câu đứng trước nó hay không.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì LLM sinh chữ `[3]` theo xác suất câu văn giống tài liệu học thuật, chứ không tự động mở kiểm tra chéo logic giữa nhận định và đoạn nguồn gốc.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhân viên chăm sóc khách hàng trả lời về chính sách bảo hành: họ **trích nguyên câu điều khoản ra trước rồi mới giải thích** (`quote-then-answer`), gửi kèm **link bấm thẳng vào đúng đoạn + ngày cập nhật mới nhất**, và có nút thích/không thích kèm lý do để cải thiện dần.

> **Giới hạn của phép ẩn dụ:** Kiểm tra bằng code (`validate()`) phát hiện ngay ID trích dẫn trống hoặc vượt giới hạn (vd `[9]` khi chỉ có 5 nguồn), nhưng để biết nguồn `[3]` có **thật sự ủng hộ ý nghĩa** câu đó không thì vẫn cần **bộ kiểm tra NLI hoặc LLM nhỏ (`claim check`)**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng trên sơ đồ:** `Question + sources` → **`Generate` (kèm citations)** → **`Verify claims` (từng câu có được hỗ trợ?)**:
- **Có:** **`Return answer` + clickable citations**.
- **Không:** **`Repair or abstain`** (tìm lại `re-retrieve` hoặc trả lời *"I don't know"*).

**Cấu trúc đầu ra có thể kiểm tra (`Structured, citable output`):**
- `Claim`: `{ text, source_ids: list[int] }`
- `Answer`: `{ answer (markdown có [n]), claims, confidence: "high | medium | low", missing_info }`
- Hàm `validate()`: đánh cờ bất kỳ `claim` nào **không có `source_ids` (chưa trích dẫn)** và bất kỳ ID nào **`< 1` hoặc `> n_sources` (trích dẫn không hợp lệ)**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**4 kỹ thuật Grounding:**
- **`Quote-then-answer`:** yêu cầu trích câu gốc làm bằng chứng trước, rồi mới viết câu trả lời.
- **`Claim check`:** dùng mô hình NLI hoặc LLM nhỏ kiểm từng nhận định đối chiếu nguồn.
- **Nhiệt độ thấp (`Temperature 0–0.3`)** cho hỏi đáp sự thật (`factual QA`).
- **Đường từ chối (`Abstain path`):** điểm rerank thấp hoặc kiểm tra fail → từ chối lịch sự.

**4 mẫu UX xây niềm tin:**
1. Hiển thị trích dẫn dạng **link bấm tới đúng mục hoặc trang**.
2. **Stream câu trả lời trước**, rồi gắn danh sách nguồn ngay sau.
3. Hiển thị ngày **cập nhật gần nhất (`last updated`)** của từng nguồn.
4. Nút **Thumbs up/down kèm lý do** → đẩy thẳng vào bộ eval.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã đi hết cả **4 phần nền tảng** của RAG! Giờ hãy bước vào **Phần V (Các mẫu nâng cao)** để giải quyết 3 bài toán hóc búa nhất: (1) chunk nhỏ tìm sắc nhưng chunk lớn trả lời mới đủ ý (**`16 · Small-to-big & contextual retrieval`**), (2) câu hỏi về mối quan hệ & tổng thể toàn kho (**`17 · GraphRAG`**), và (3) câu hỏi đa chặng cần AI tự tìm nhiều vòng (**`18 · Agentic RAG`**).

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Bắt buộc trả cấu trúc `Claim + source_ids`, chạy `validate()` chặn trích dẫn rỗng/lỗi ID, và dùng **quote-then-answer / claim check** ở `temperature 0–0.3`.
- **Trích dẫn cũng có thể bịa** — luôn kiểm tra lại xem nguồn có thực sự hỗ trợ câu văn không.
$md$,
        E'- Trả cấu trúc có kiểm tra: Claim {text, source_ids} + Answer {answer, claims, confidence, missing_info}; validate() bắt claim thiếu nguồn hoặc id ngoài phạm vi.\n- 4 kỹ thuật grounding: quote-then-answer, claim check (NLI/LLM nhỏ), temperature 0–0.3, abstain path.\n- UX tăng niềm tin: link bấm thẳng tới mục/trang, stream + gắn nguồn, ngày last updated, thumbs up/down đưa vào eval.\n- Cạm bẫy: dấu [3] không tự chứng minh tính đúng đắn — phải verify faithfulness.',
        'Bước sang Phần V (mẫu nâng cao), bài đầu tiên tách biệt "chunk nhỏ để tìm" khỏi "chunk lớn để trả lời" bằng Small-to-big & contextual retrieval.',
        '{"lanes":["01 / Generate and verify","02 / Outcomes"],"nodes":["Question + sources","Generate (with citations)","Verify claims","Repair or abstain","Return answer (+ clickable citations)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'generation'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c43 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l43, (VALUES
        ('RAG-15-1', 'Claim + source_ids validation', 'Kiểm tra cấu trúc nhận định & trích dẫn', 'Ràng buộc mỗi Claim gắn với source_ids hợp lệ và dùng validate() bắt mọi ID trống hoặc nằm ngoài 1..n_sources.', 'Trích dẫn có thể bị LLM tự bịa dù tài liệu không nói tới.', 'Mọi câu trả lời RAG production đòi hỏi độ tin cậy cao.', 'Kết hợp quote-then-answer + NLI/LLM nhỏ claim check + temperature 0–0.3.', 'Tin ngay rằng có dấu [2] trong câu là đã grounded.', 1),
        ('RAG-15-2', 'Trust-building citation UX', 'UX trích dẫn tạo niềm tin', 'Gắn link bấm thẳng tới trang/mục, hiện ngày cập nhật cuối và thu thập thumbs up/down có lý do.', 'Giúp người dùng tự kiểm chứng nhanh và tạo vòng phản hồi eval thật.', 'Giao diện sản phẩm RAG.', 'Stream câu trả lời mượt mà rồi gắn nguồn ngay bên dưới.', 'Hiển thị trích dẫn tĩnh không bấm được và thiếu ngày cập nhật.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l43, (VALUES
    (1, 'DEBUGGING', 'Câu trả lời có ghi "Phí hủy là 5% [3]" nhưng chỉ có 5 nguồn và thực tế nguồn [3] nói về phí giao hàng. Hàm `validate()` đơn thuần kiểm tra ID có bắt được lỗi này không?', 'Phân biệt kiểm tra ID hợp lệ và kiểm tra ý nghĩa.', 'Không! ID 3 vẫn nằm trong khoảng 1..5 nên validate() cơ bản không thấy lỗi. Phải thêm bước claim check (NLI hoặc LLM nhỏ) kiểm xem nguồn 3 có thật sự ủng hộ nhận định "phí hủy là 5%" không.'),
    (2, 'REFLECTION', 'Nên đặt `temperature` trong khoảng nào cho tác vụ hỏi đáp sự thật (factual QA) trong RAG?', 'Cần câu trả lời bám sát nguồn, ít sáng tạo.', 'Đặt `0–0.3` để mô hình bám chắc bằng chứng và ổn định qua các lần chạy.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l44 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t16-small-to-big-contextual', '#rag-t16', 44, 17,
        '16 · Small-to-big & Contextual retrieval: Tách riêng "cái dùng để tìm" và "cái dùng để đọc"',
        'So sánh 5 mẫu nâng cao (Parent-child, Sentence window, Contextual retrieval, Summary index, Late chunking) và mẹo prompt caching khi tạo dòng ngữ cảnh cho từng chunk.',
        20,
        'Hiểu cách giải triệt để mâu thuẫn giữa chunk nhỏ (tìm sắc) và chunk lớn (trả lời đủ ý) bằng Parent-child hoặc Contextual retrieval mà không đội chi phí API.',
        'Ở bài 05 bạn thấy chunk nhỏ giúp tìm sắc nét nhưng mất ngữ cảnh; chunk lớn giữ ngữ cảnh nhưng loãng vector. Nếu buộc phải dùng CÙNG một kích thước cho cả hai việc, bạn luôn phải hy sinh một nửa.',
        '**Small-to-big** và **Contextual retrieval** tách rời **đơn vị dùng để lập chỉ mục/tìm kiếm** khỏi **đơn vị đưa cho LLM đọc** — vừa tìm cực sắc, vừa đủ ngữ cảnh để trả lời.',
        'Giống như **tìm bằng thẻ mục lục nhỏ nhưng đọc bằng cả chương sách**: bạn gõ từ khóa vào thẻ chỉ mục cực ngắn (`child ~200 tok` hoặc `raw chunk + dòng bối cảnh`), tìm trúng là rút hẳn **cả mục sách `1.500` từ (`parent`)** đưa cho LLM đọc!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Đoạn tốt nhất để so khớp thì nhỏ; đoạn tốt nhất để trả lời thì lớn.** Các mẫu trong bài này giải quyết triệt để mâu thuẫn đó bằng cách **tách biệt cái bạn tìm (`search unit`) khỏi cái bạn gửi cho LLM (`return unit`)**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Một câu cụt kiểu *"Doanh thu tăng 3%"* nằm tách rời khỏi báo cáo khiến cả embedding lẫn BM25 đều không biết đây là doanh thu quý nào, của công ty nào hay khu vực nào.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì cách làm mặc định dùng **đúng một chunk duy nhất** cho cả hai nhiệm vụ đối lập nhau: nhiệm vụ tìm kiếm (cần sắc nét, cô đọng) và nhiệm vụ trả lời (cần đầy đủ bối cảnh xung quanh).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhân viên lưu trữ:
- **`Parent-child`:** tìm theo câu tóm gọn ở từng thẻ con (`~200` tokens), lấy ra đưa sếp thì lấy cả tập hồ sơ cha (`~1.500` tokens).
- **`Contextual retrieval`:** dán thêm một mảnh giấy nhỏ ghi *"ACME Q2-2025 10-Q, EMEA"* lên câu *"Doanh thu tăng 3%"* **đúng 1 lần lúc xếp kho (`index time`)** để về sau tìm gì cũng trúng!

> **Giới hạn của phép ẩn dụ:** Tạo câu ngữ cảnh bằng LLM cho **từng chunk** phải gửi lại toàn bộ tài liệu gốc — nếu không bật **prompt caching** ở tiền tố tài liệu, chi phí lập chỉ mục sẽ tăng cao.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**5 mẫu tách rời `tìm` và `trả lời`:**

| Mẫu | Dùng để lập chỉ mục / tìm | Đưa cho LLM đọc | Phù hợp nhất khi |
| --- | --- | --- | --- |
| **`Parent-child`** | Các đoạn con nhỏ (`~200 tok`) | Cả mục cha lớn (`~1.500 tok`) | Tài liệu dài có cấu trúc |
| **`Sentence window`** | Từng câu đơn lẻ | Câu đó `± N` câu lân cận | Văn bản giàu sự thật cô đặc |
| **`Contextual retrieval`** | Chunk **+ 1–2 câu ngữ cảnh do LLM viết** | Chunk gốc (`raw chunk`) | Các đoạn đứng một mình vô nghĩa |
| **`Summary index`** | Tóm tắt tài liệu / mục | Cả mục đầy đủ | Câu hỏi rộng (*"X nói về gì?"*) |
| **`Late chunking`** | Nhúng cả tài liệu dài rồi gom (`pool`) theo từng chunk | Chunk tương ứng | Mô hình embedding hỗ trợ ngữ cảnh dài |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Quy trình tạo `Contextual chunk`:**
- Prompt gửi `<document>...</document>` kèm 1 chunk, yêu cầu LLM viết **1–2 câu đặt chunk vào đúng vị trí trong tài liệu** chỉ nhằm cải thiện tìm kiếm.
- Lưu `"context + chunk"` để **embed VÀ lập chỉ mục BM25**, nhưng lúc trả lời vẫn chỉ hiển thị `raw chunk` (gọn và trung thực).
- **Mẹo sản xuất:** dùng **model nhỏ + `prompt caching` trên tiền tố `<document>`**. Anthropic ghi nhận **giảm mạnh tỷ lệ tìm kiếm thất bại** khi kết hợp cùng contextual BM25 và reranking.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Tất cả kỹ thuật từ bài 01 đến 16 đều dựa trên **tìm các đoạn văn giống câu hỏi**. Nhưng với câu hỏi *"ai đang làm việc với ai trong dự án nào?"* hoặc *"tóm tắt 3 rủi ro lớn nhất xuyên suốt toàn bộ 500 hợp đồng"*, vector RAG bó tay! Lúc này ta cần bài **17 · GraphRAG**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Tách riêng đơn vị tìm kiếm và đơn vị đưa LLM đọc** bằng `Parent-child` (~200 → ~1.500 tok), `Sentence window`, hoặc `Contextual retrieval`.
- Khi làm `Contextual retrieval`, **luôn bật prompt caching** trên tiền tố tài liệu + dùng model nhỏ và kết hợp contextual BM25 + reranking.
$md$,
        E'- 5 mẫu tách search khỏi generate: Parent-child (~200 → ~1.500 tok), Sentence window (±N câu), Contextual retrieval (chunk + 1–2 câu ngữ cảnh LLM), Summary index, Late chunking.\n- Contextual retrieval: embed + BM25 index trên "context + chunk" nhưng cho LLM đọc raw chunk.\n- Dùng model nhỏ + prompt caching trên tiền tố tài liệu để tiết kiệm chi phí.',
        'Khi câu hỏi đòi hỏi lần theo mối quan hệ giữa các thực thể hoặc tổng hợp chủ đề xuyên suốt toàn bộ kho tài liệu, ta cần nâng cấp lên GraphRAG.',
        '{"lanes":["01 / Small-to-big (parent-child)","02 / Contextual retrieval"],"nodes":["Small children (~200 tok)","Precise match","Return parent (~1,500 tok)","Raw chunk","LLM context line","Embed + BM25 index"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'advanced-patterns'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c44 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l44, (VALUES
        ('RAG-16-1', 'Parent-child retrieval', 'Truy xuất Nhỏ-lên-Lớn (Parent-child)', 'Đánh chỉ mục các chunk con nhỏ (~200 tok) để tìm sắc, nhưng trả về mục cha lớn (~1.500 tok) cho LLM.', 'Giải quyết mâu thuẫn giữa tìm sắc và đủ ngữ cảnh.', 'Tài liệu dài có cấu trúc rõ ràng.', 'Tránh trả trùng cùng 1 parent khi nhiều child cùng trúng.', 'Chỉ index chunk 1.500 tok làm loãng vector.', 1),
        ('RAG-16-2', 'Contextual retrieval', 'Truy xuất có ngữ cảnh (Contextual retrieval)', 'Dùng LLM nhỏ gắn thêm 1–2 câu định vị chunk trong tài liệu lúc index, bật prompt caching cho tài liệu gốc.', 'Cứu những câu cụt như "Doanh thu tăng 3%" không thể tìm thấy một mình.', 'Kho tài liệu báo cáo, tài chính, kỹ thuật.', 'Kết hợp contextual BM25 + reranking.', 'Quên bật prompt caching khiến chi phí re-index tăng vọt.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l44, (VALUES
    (1, 'REFLECTION', 'Vì sao khi triển khai Contextual retrieval ở quy mô lớn, ta BẮT BUỘC phải nghĩ tới `prompt caching`?', 'Mỗi chunk cần nhìn cả tài liệu gốc.', 'Vì ta phải gửi toàn bộ tài liệu `<document>` kèm từng chunk để LLM viết dòng ngữ cảnh; không cache tiền tố tài liệu sẽ phải trả tiền đọc đi đọc lại cùng một tài liệu rất tốn kém.'),
    (2, 'PREDICTION', 'Trong mô hình Parent-child, nếu bạn index các đoạn con 200 tokens nhưng 3 đoạn con liên tiếp đều nằm trong cùng top-5 kết quả, khi trả về parent 1.500 tokens bạn cần làm gì?', 'Tránh trùng lặp ngữ cảnh.', 'Khử trùng lặp (dedupe) theo parent ID để chỉ đưa mục cha đó vào prompt LLM đúng 1 lần, tránh lãng phí token.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l45 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t17-graphrag', '#rag-t17', 45, 18,
        '17 · GraphRAG: Hiểu mối quan hệ & tổng hợp chủ đề toàn kho tài liệu',
        'Hiểu 6 bước xây dựng và truy vấn GraphRAG (extract → entity resolution → Leiden clustering → community summaries → local/global search), so sánh với Vector RAG và quy tắc lai thắng thế.',
        25,
        'Biết chính xác khi nào nên và không nên đầu tư vào GraphRAG, phân biệt Local search vs Global search và hiểu vì sao kiến trúc hybrid (vector + BM25 + graph) là lựa chọn khôn ngoan nhất.',
        'Vector RAG chỉ tìm những đoạn văn *trông giống câu hỏi*. Nó bó tay trước câu hỏi liên kết nhiều bước (*"ai làm cùng ai trong dự án X?"*) hoặc câu hỏi tổng hợp toàn kho (*"những rủi ro chung trong cả bộ hợp đồng là gì?"*).',
        '**GraphRAG** trích xuất **thực thể và mối quan hệ** thành đồ thị tri thức, gom thành các cộng đồng chủ đề (`Leiden`) kèm tóm tắt sẵn — nhờ đó trả lời được cả **câu hỏi liên kết cục bộ (`local search`)** lẫn **tổng hợp toàn kho (`global search`)**.',
        'Giống như tấm **bản đồ mạng lưới điều tra** trên tường có ghim ảnh nhân vật, sợi dây nối quan hệ và tờ ghi chú tóm tắt từng nhóm băng đảng: hỏi mối liên hệ cụ thể thì **lần theo sợi dây (`local`)**, hỏi xu hướng chung của cả vụ án thì **đọc tóm tắt từng nhóm (`global`)**!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**GraphRAG** bổ sung lớp **đồ thị tri thức** vào bên cạnh tìm kiếm vector. Mục tiêu là trả lời xuất sắc các câu hỏi **quan hệ/đa chặng** và **tổng hợp toàn kho** mà không thay thế mù quáng Vector RAG.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu ép GraphRAG chạy cho mọi hệ thống:
1. Chi phí lập chỉ mục cực đắt (phải gọi LLM trích xuất trên **từng chunk**).
2. Nếu kho tài liệu **thay đổi từng giờ**, việc cập nhật đồ thị rất nặng nề.
3. Với câu hỏi tra cứu 1 đoạn đơn giản, Vector RAG nhanh hơn và rẻ hơn nhiều.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì tìm kiếm vector chỉ nhìn khoảng cách giữa 2 đoạn đơn lẻ, không lưu cấu trúc **Ai → Làm gì → Với ai**, và không có bản tóm tắt theo cụm (`community summaries`) phủ toàn kho.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung thủ thư: để tìm **1 con số cụ thể trong 1 trang sách**, tra mục lục vector là xong ngay; nhưng để trả lời *"3 chủ đề xung đột lớn xuyên suốt cả 50 tập hồ sơ lịch sử là gì?"*, bạn cần bảng sơ đồ nhân vật và tóm tắt từng giai đoạn (`community summaries`).

> **Giới hạn của phép ẩn dụ:** Vẽ sơ đồ nhân vật thủ công thì chậm nhưng ít trùng tên; còn LLM trích xuất tự động rất dễ tạo nút trùng (vd *"Cty A"* và *"A Corp"*) — nên bước **`Entity resolution` (gộp thực thể trùng)** là bắt buộc.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**6 bước hoạt động của GraphRAG:**
1. **Trích xuất (`Extract`):** LLM lấy ra **thực thể, quan hệ và nhận định** từ từng chunk.
2. **Hợp nhất thực thể (`Entity resolution`):** gộp các nút trùng lặp thành một đồ thị thống nhất.
3. **Phân cụm (`Cluster`):** dùng thuật toán (vd **`Leiden`**) chia đồ thị thành các **cộng đồng (`communities`)**.
4. **Tạo tóm tắt sẵn (`Community summaries`):** sinh 1 bản tóm tắt cho mỗi cộng đồng.
5. **Tìm cục bộ (`Local search`):** bắt đầu từ các thực thể trong câu hỏi → mở rộng các **nút hàng xóm**.
6. **Tìm toàn cục (`Global search`):** chạy **`map`** qua các bản tóm tắt cộng đồng → **`reduce`** về một câu trả lời duy nhất.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)

| Nên dùng GraphRAG khi | BỎ QUA GraphRAG khi |
| --- | --- |
| Câu hỏi về **mối quan hệ** (*"ai làm việc với ai về việc gì"*) | Chỉ cần tra cứu gói gọn trong **1 đoạn văn** |
| Cần **tổng hợp toàn kho**: chủ đề, rủi ro, xu hướng | Kho tài liệu **cập nhật từng giờ** (quá đắt để giữ tươi) |
| Dữ liệu giàu thực thể: hợp đồng, điều tra, nghiên cứu, CRM | Không có ngân sách chạy LLM trích xuất qua từng chunk |

**So sánh nhanh `Vector RAG` vs `GraphRAG`:**
- Chi phí index: **thấp** vs **cao**.
- Tra sự thật cụ thể: **xuất sắc** vs tốt.
- Đa chặng / quan hệ: yếu vs **mạnh**.
- Tổng hợp toàn cục: kém vs **mạnh**.
- Độ tươi (`freshness`): dễ cập nhật tăng dần vs khó hơn (rebuild từng phần).

**Quy tắc nhớ nhanh (`Rule of thumb`):** **Kiến trúc lai thắng thế!** Giữ **vector + BM25** làm đường mặc định, và **chỉ định tuyến các câu hỏi quan hệ hoặc toàn cục sang đồ thị**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Chỉ còn 1 bài cuối cùng của khóa **RAG Thực Chiến**! Thay vì chạy một lượt `retrieve → generate` cố định, khi gặp câu hỏi cần tra nhiều kho khác nhau (`vector`, `web/API`, `SQL`, `graph`) và tự tinh chỉnh đến khi đủ bằng chứng, ta bước sang **18 · Agentic RAG**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- 6 bước: `Extract → Entity resolution → Leiden communities → Community summaries → Local search (neighbours) / Global search (map-reduce)`.
- **Đừng thay thế Vector RAG bằng GraphRAG** — giữ Vector + BM25 mặc định, chỉ rẽ câu hỏi quan hệ/toàn cục sang Graph.
$md$,
        E'- 6 bước GraphRAG: Extract → Entity resolution → Cluster (Leiden) → Community summaries → Local search (entities → neighbours) / Global search (map-reduce summaries).\n- Chỉ dùng khi giàu thực thể, cần hỏi quan hệ hoặc tổng hợp toàn kho; bỏ qua nếu chỉ lookup 1 đoạn hoặc corpus đổi mỗi giờ.\n- Rule of thumb: giữ Vector + BM25 mặc định, chỉ định tuyến câu relational/global sang Graph.',
        'Bài cuối cùng của khóa RAG kết hợp sức mạnh truy xuất với vòng lặp tác tử: Agentic RAG.',
        '{"lanes":["01 / Build (index time)","02 / Local search","03 / Global search"],"nodes":["Extract","Entity resolution","Cluster (Leiden)","Community summaries","Question","Local search","Global search","Reduce to one answer"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'advanced-patterns'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c45 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l45, (VALUES
        ('RAG-17-1', 'Local vs Global GraphRAG search', 'Tìm cục bộ vs toàn cục trong GraphRAG', 'Local search mở rộng hàng xóm từ thực thể trong câu hỏi; Global search map-reduce qua tóm tắt các cộng đồng Leiden.', 'Giải quyết câu hỏi quan hệ nhiều bước và câu hỏi tổng hợp toàn bộ kho tài liệu.', 'Hợp đồng, nghiên cứu, điều tra, CRM.', 'Dùng hybrid: Vector+BM25 mặc định, Graph chỉ cho câu relational/global.', 'Dựng GraphRAG tốn kém cho kho FAQ thay đổi từng giờ.', 1),
        ('RAG-17-2', 'Entity resolution', 'Hợp nhất thực thể trùng lặp', 'Gộp các cách gọi khác nhau của cùng một đối tượng thành một nút duy nhất trong đồ thị.', 'Nếu không gộp, đồ thị bị phân mảnh và tìm kiếm hàng xóm bỏ sót mối liên hệ.', 'Bước 2 khi xây dựng GraphRAG.', 'Chạy sau bước LLM extract và trước khi phân cụm Leiden.', 'Bỏ qua hợp nhất khiến "ACME" và "ACME Corp" thành 2 thực thể rời rạc.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l45, (VALUES
    (1, 'REFLECTION', 'Hệ thống hỗ trợ khách hàng của bạn cập nhật tài liệu trạng thái sự cố 20 phút một lần và 95% câu hỏi chỉ cần tra 1 đoạn hướng dẫn. Có nên chuyển sang GraphRAG không?', 'Xem bảng Skip it when.', 'Không nên! Chi phí LLM extraction quá cao để giữ tươi dữ liệu đổi liên tục, và Vector + BM25 đã giải quyết xuất sắc câu hỏi tra cứu 1 đoạn.'),
    (2, 'PREDICTION', 'Với câu hỏi "Tóm tắt 5 rủi ro pháp lý lặp lại nhiều nhất trên toàn bộ 1.000 hợp đồng", GraphRAG nên dùng `Local search` hay `Global search`?', 'Phân biệt câu hỏi thực thể cụ thể vs câu hỏi toàn kho.', 'Dùng Global search (map qua các community summaries rồi reduce thành 1 câu trả lời duy nhất).')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l46 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t18-agentic-rag', '#rag-t18', 46, 19,
        '18 · Agentic RAG: Tự quyết tìm ở đâu, kiểm tra đã đủ chưa và biết giữ đường nhanh',
        'So sánh 5 mẫu Agentic RAG (Router, Iterative retrieval, CRAG, Self-RAG, Deep research), khung vòng lặp tối thiểu 5 bước và lưu ý giữ non-agentic fast path.',
        20,
        'Chọn đúng mức độ tự chủ cho RAG từ Router rẻ nhất đến Deep research và cài đặt vòng lặp tìm kiếm có trần bước cứng.',
        'Một lượt `retrieve → generate` cố định thất bại khi thông tin rải ở nhiều nguồn (vector, SQL, web, graph) hoặc lần tìm đầu không đủ. Nhưng thả vòng lặp agent cho mọi câu hỏi lại nhân đôi độ trễ và chi phí trên luồng đơn giản.',
        '**Agentic RAG** thay đường ống tìm 1 lần cố định bằng một **vòng lặp tác tử có trần bước**: tự chọn công cụ tìm, tự đọc kiểm chứng xem đã đủ bằng chứng chưa, chưa đủ thì viết lại truy vấn hoặc đổi nguồn khác.',
        'Giống như thám tử có 4 quyển sổ (**Vector search**, **Web/API**, **SQL**, **Graph**): gặp câu hỏi dễ thì tra nhanh 1 quầy lấy ngay (`fast path`), gặp vụ phức tạp mới mở nhiều sổ, đối chiếu xem còn thiếu manh mối nào rồi tra tiếp — nhưng **hết 5 bước** là phải báo cáo chứ không tra vô tận!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Agentic RAG** biến bước truy xuất thành quyết định động của mô hình. Mục tiêu là **nắm đủ 5 cấp mẫu từ rẻ đến sâu** và **luôn giữ một đường chạy nhanh không dùng agent (`non-agentic fast path`)** cho đa số lưu lượng đơn giản.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Cạm bẫy (`Pitfall`): **Agent nhân lên độ trễ và chi phí!** Nếu câu hỏi đơn giản kiểu *"giờ mở cửa?"* cũng phải đi qua vòng lặp lập kế hoạch – gọi tool – tự chấm – tổng hợp, bạn sẽ trả tiền gấp nhiều lần cho thứ vốn chỉ cần 1 lần hybrid search.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta đánh đồng mọi câu hỏi với câu hỏi đa chặng (`multi-hop`), quên rằng **phần lớn lưu lượng thực tế không cần vòng lặp**.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung quầy thông tin sân bay: câu *"nhà vệ sinh ở đâu?"* nhân viên trả lời ngay (**fast path**); câu *"tôi bị lỡ chuyến nối, muốn đổi vé qua Frankfurt bằng điểm thành viên và kiểm tra quy định visa"* thì nhân viên phải tra hệ thống bay, gọi bộ phận vé, tra quy định visa nhiều vòng (**iterative / agentic**).

> **Giới hạn của phép ẩn dụ:** Nhân viên tự ước lượng lúc nào dừng; trong code, bạn bắt buộc đặt **`for step in range(5)`** (trần cứng số bước + token) và **ghi log mọi lời gọi công cụ**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng trên sơ đồ:** `Question` → **`Agent (LLM)`** (lập kế hoạch · quyết định · phản chiếu) → gọi linh hoạt 4 công cụ (**`Vector search`**, **`Web / live API`**, **`SQL`**, **`Graph`**) → **`Enough evidence?`**
- Đủ (**Yes**) → **`Answer + cite`**.
- Chưa đủ (**No**) → tinh chỉnh truy vấn hoặc đổi tool khác, **tối đa `N` bước**.

**5 mẫu Agentic RAG từ nhẹ đến nặng:**
1. **`Router`:** chọn 1 index hoặc 1 tool cho mỗi câu — **hình thức agentic rẻ nhất**.
2. **`Iterative retrieval`:** tìm, đọc, phát truy vấn tiếp cho phần còn thiếu (`multi-hop`).
3. **`Corrective RAG (CRAG)`:** chấm điểm tài liệu tìm được; nếu yếu thì viết lại câu hỏi hoặc **rẽ sang web search**.
4. **`Self-RAG / reflection`:** mô hình tự phê bình bản nháp về độ bám nguồn/đầy đủ rồi sửa lại.
5. **`Deep research`:** chia câu hỏi con, chạy nhiều lượt tìm song song và tổng hợp báo cáo.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Vòng lặp gọi công cụ tối thiểu (không chú thích trong code):**
- Định nghĩa công cụ `search_docs` với `input_schema` nhận `query: string`.
- Chạy `for step in range(5)` — **trần cứng số bước**: gọi model kèm tools + messages và nối lượt `assistant`.
- Nếu `stop_reason` khác `tool_use` thì `break` (đã có câu trả lời cuối); ngược lại chạy tìm kiếm cho từng khối `tool_use` và nối các `tool_result`.

**Nhắc lại cạm bẫy:** Giới hạn số bước và token, ghi log mọi lời gọi tool, và **giữ một `non-agentic fast path` cho các câu hỏi đơn giản**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã hoàn tất cả **19/19 bài của khóa Hệ Thống RAG Thực Chiến**! Giờ hãy sang khóa cuối cùng — **Kỹ Thuật Viết Prompt Thực Chiến (`Prompt Engineering`, 19 bài)** — để nắm sâu tận gốc cách viết chỉ dẫn, thẻ XML, CoT, thinking effort, structured output và quản lý prompt như mã nguồn!

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Chọn mức nhẹ nhất đủ dùng trong 5 mẫu: **`Router → Iterative → CRAG → Self-RAG → Deep research`**.
- **Luôn có trần cứng (`range(5)`), ghi log mọi tool call, và giữ `fast path` không dùng agent cho đa số truy vấn đơn giản.**
$md$,
        E'- 5 mẫu Agentic RAG: Router (rẻ nhất), Iterative retrieval, CRAG (chấm docs, yếu thì rewrite/web), Self-RAG, Deep research.\n- Vòng lặp tối thiểu có trần bước cứng (vd range(5)), kiểm tra stop_reason != tool_use để thoát.\n- Giữ non-agentic fast path cho câu hỏi đơn giản vì agent nhân lên độ trễ và chi phí.',
        'Khóa cuối cùng (Kỹ Thuật Viết Prompt Thực Chiến) hoàn thiện kỹ năng viết prompt chuẩn production từ nền tảng đến templates như mã nguồn.',
        '{"lanes":["01 / Agent loop","02 / Tools","03 / Exit"],"nodes":["Question","Agent (LLM)","Enough evidence?","Vector search","Web / live API","SQL","Graph","Answer + cite"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'advanced-patterns'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c46 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l46, (VALUES
        ('RAG-18-1', 'Agentic RAG spectrum', '5 cấp độ Agentic RAG', 'Đi từ Router (rẻ nhất), Iterative retrieval, CRAG, Self-RAG đến Deep research.', 'Không phải câu hỏi nào cũng cần deep research đắt tiền.', 'Khi RAG cổ điển 1 lượt bị hụt với câu multi-hop hoặc đa nguồn.', 'Giữ non-agentic fast path cho traffic đơn giản.', 'Cho mọi câu hỏi nhỏ chạy qua vòng lặp 5 bước.', 1),
        ('RAG-18-2', 'Corrective RAG (CRAG)', 'RAG tự sửa lỗi (CRAG)', 'Chấm chất lượng tài liệu tìm được; nếu yếu thì viết lại truy vấn hoặc chuyển sang tìm web.', 'Tránh ép LLM trả lời bằng các chunk không liên quan.', 'Khi kho nội bộ đôi lúc không phủ hết câu hỏi.', 'Đặt trần bước và ghi log mọi lượt fallback.', 'Chuyển sang web search mà không kiểm soát dữ liệu không tin cậy.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l46, (VALUES
    (1, 'REFLECTION', 'Hình thức nào là nhẹ và rẻ nhất trong nhóm Agentic RAG?', 'Xem danh sách 5 mẫu.', 'Router — chỉ chọn đúng 1 index hoặc 1 tool phù hợp cho mỗi câu hỏi rồi thực hiện 1 lượt duy nhất.'),
    (2, 'PREDICTION', '80% câu hỏi người dùng rất đơn giản nhưng bạn vẫn chạy toàn bộ qua Agentic RAG 5 bước. Hậu quả rõ nhất là gì?', 'Xem Pitfall bài 18.', 'Độ trễ và chi phí API bị nhân lên nhiều lần không cần thiết. Cần có non-agentic fast path cho câu hỏi đơn giản.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;
