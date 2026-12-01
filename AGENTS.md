# AGENTS.md — Let's Play

Hướng dẫn cho AI làm việc trong repository này. Áp dụng cho toàn repo, trừ phần có hướng dẫn riêng cụ thể hơn. Tuân thủ chỉ dẫn của môi trường và yêu cầu hiện tại của người dùng; không dùng mẫu skill để mở rộng phạm vi công việc.

## 1. Nguồn sự thật và cách đọc context

- Đọc yêu cầu hiện tại, tài liệu liên quan trong `docs/`, rồi đối chiếu source, test và cấu hình trước khi kết luận hoặc sửa.
- Phân biệt **yêu cầu của người dùng**, **hành vi đã triển khai**, **hợp đồng API được tài liệu hóa**, **đề xuất** và **giả thuyết**. Chúng không tự động tương đương nhau.
- Không bịa tính năng, endpoint, field, mã lỗi, quy tắc nghiệp vụ, dữ liệu tài khoản, kết quả test hoặc khả năng của tool. Phần chưa đủ bằng chứng phải ghi `[cần xác nhận]` hoặc `[chưa kiểm chứng]`.
- `docs/plans/PLANS.md` là kế hoạch; `docs/todo/log-issue.txt` và `docs/todo/desc.txt` ghi yêu cầu/triệu chứng. Không xem mọi mục trong đó là tính năng đã có hoặc nguyên nhân đã xác minh.
- Nếu docs và code mâu thuẫn, chỉ rõ hai nguồn và phần lệch. Không âm thầm chọn một bên rồi viết lại yêu cầu của người dùng.
- Không tìm thấy trong repo chỉ có nghĩa là chưa tìm thấy bằng chứng tại đây, không chứng minh backend hoặc hệ thống khác chưa có tính năng.
- Đọc có mục tiêu; không nạp toàn bộ docs, skill hay generated code vào mỗi task.

| Nguồn | Dùng để xác định |
| --- | --- |
| [README.md](README.md), [melos.yaml](melos.yaml), các `pubspec.yaml` | Setup, lệnh, package và dependency thực tế |
| [PRODUCT.md](PRODUCT.md) | Bối cảnh sản phẩm; đối chiếu yêu cầu mới nếu có thay đổi |
| [docs/API_DOCS.md](docs/API_DOCS.md) | Hợp đồng REST đang được tài liệu hóa |
| [data/README.md](data/README.md) | Tổ chức repository, credential, SSE và kiểm thử data |
| [docs/SUPABASE.md](docs/SUPABASE.md) | Tích hợp Supabase tùy chọn |
| `docs/prototype-recovered/`, `docs/todo/` | Prototype, ảnh và mô tả đúng task được giao |
| [analysis_options.yaml](analysis_options.yaml), `nals_lints/` | Lint và convention có trong base |
| [docs/requirements/README.md](docs/requirements/README.md) | Quy trình ghi yêu cầu mới để trao đổi với backend |

Một số docs là tài liệu cục bộ đang bị Git ignore. Nếu file được tham chiếu không có trong checkout, báo thiếu và tìm bằng chứng từ source; không tự viết nội dung thay cho tài liệu chưa đọc.

## 2. Cấu trúc base đã xác minh

Đây là **Flutter/Dart monorepo dùng Melos**, không phải một ứng dụng Android thuần Kotlin/Compose. Root package quản lý Melos; ứng dụng nằm trong `app/`.

| Package/thư mục | Vai trò trong base |
| --- | --- |
| `app/lib/` | Giao diện Flutter, Bloc, navigation, DI và cấu hình app |
| `app/lib/ui/` | Màn hình/feature và Bloc tương ứng |
| `app/lib/base/` | `BasePageState`, `BaseBloc`, xử lý loading và exception chung |
| `app/lib/common_view/`, `app/lib/shared_view/` | Widget, shell và thành phần giao diện dùng chung |
| `app/lib/resource/styles/`, `app/assets/` | Style, font, icon và asset của app |
| `domain/lib/src/` | Entity, hợp đồng repository, use case và navigation abstraction |
| `data/lib/src/` | Repository implementation, API client/model/mapper, database, preference, Supabase |
| `shared/lib/src/` | Utility, constant, exception và cấu hình dùng chung |
| `resources/` | Localization và tài nguyên của package resources |
| `initializer/` | Điều phối khởi tạo shared, data, domain và app |
| `nals_lints/` | Custom lint của base |
| `app/android/`, `app/ios/` | Host native, build, permission, launcher và splash |

Bằng chứng: manifest từng package, [BasePageState](app/lib/base/base_page_state.dart), [BaseBloc](app/lib/base/bloc/base_bloc.dart), [BaseFutureUseCase](domain/lib/src/usecase/base/future/base_future_use_case.dart) và [AppInitializer](initializer/lib/src/app_initializer.dart).

- State management đang dùng `flutter_bloc`; navigation dùng `auto_route`; DI dùng `get_it` và `injectable`; model/codegen dùng `freezed`. REST client nằm ở data và dùng Dio.
- Giữ chiều phụ thuộc hiện có: app gọi use case/domain abstraction; data triển khai hợp đồng domain. Không cho domain phụ thuộc data hoặc app.
- Không áp đặt quy tắc “domain phải là pure Dart” lên base này: manifest domain hiện có Flutter, resources và shared.
- Không xem mọi công nghệ được liệt kê trong README là tính năng đang hoạt động. Xác minh nơi gọi và cấu hình runtime khi task chạm đến chúng.

## 3. Dùng skill trong repository

Bộ [agent-bootstrap](skills/agent-bootstrap/.agent-bootstrap/README.md) là tài liệu/mẫu để xây hướng dẫn agent. File này vận dụng nguyên tắc khảo sát có bằng chứng, tái sử dụng, sửa đúng phạm vi và xác minh thật; không tuyên bố đã cài một hệ thống hook, role hay automation từ các mẫu đó.

| Công việc | Tài liệu cần đọc khi áp dụng |
| --- | --- |
| Thiết kế, triển khai hoặc tinh chỉnh UI | [skills/impeccable/SKILL.md](skills/impeccable/SKILL.md), rồi reference đúng loại việc |
| Debug lỗi | Quy trình trong [debug/SKILL.md](skills/agent-bootstrap/.agent-bootstrap/samples/skills/debug/SKILL.md): tái hiện → khoanh vùng → chẩn đoán → sửa |
| Sắp tạo helper/widget/mapper/utility dùng chung | [reuse-scan/SKILL.md](skills/agent-bootstrap/.agent-bootstrap/samples/skills/reuse-scan/SKILL.md): tìm chỗ đã có, cân nhắc mở rộng trước khi viết mới |
| Review thay đổi | [code-review/SKILL.md](skills/agent-bootstrap/.agent-bootstrap/samples/skills/code-review/SKILL.md): correctness, security, performance, style và reuse |

- Đọc skill trước khi áp dụng, giải quyết đường dẫn script/reference từ thư mục chứa chính skill đó.
- Các file trong `agent-bootstrap/.../samples/` vẫn là mẫu có placeholder. Áp dụng nguyên tắc phù hợp với app/domain/data/shared thực tế; không chép nguyên tên tầng, lệnh, ngưỡng hoặc đường dẫn chưa tồn tại.
- Không tự tạo state directory, agent profile, hook, CI hay cài tool chỉ vì mẫu có nhắc tới. Dùng quy trình trực tiếp trong phiên nếu chưa có hạ tầng tương ứng.
- Với UI, giữ Flutter, component, token và thiết kế được người dùng chỉ định. Không tự thay bằng một design system hoặc stack khác.

<!-- shared-personal-skills -->
For tasks matching an installed personal skill, read `C:/Users/ASUS/.agents/SKILLS.md` for the shared selection rules, then load the relevant skill. Resolve script paths from that skill's own directory. The user's request and applicable project instructions govern the task.
<!-- /shared-personal-skills -->

Quy tắc personal skill trên áp dụng khi skill đó được cài trong môi trường làm việc. Nếu đường dẫn cá nhân không có ở máy khác, báo rõ và dùng tài liệu repo phù hợp; không giả vờ đã đọc.

## 4. Quy tắc sửa code theo base

- Với feature theo Bloc, đọc màn hình và Bloc gần nhất để giữ cách dùng `BasePageState`, `BaseBloc`, event/state và `runBlocCatching`. Không thay cơ chế loading/exception/DI chung chỉ để xử lý một màn hình.
- Giữ business logic và gọi repository theo use case hiện có. Không gọi Dio hoặc tự ánh xạ response REST ngay trong widget.
- API/model/mapper ở data; entity/hợp đồng/use case ở domain; tương tác và state giao diện ở app. Đối chiếu cấu trúc feature tương tự trước khi thêm file.
- Tái sử dụng component trong `common_view/`, `shared_view/`, style và localization hiện có. Kiểm tra usages trước khi đổi component chung.
- Giữ cách đăng ký DI bằng injectable. Khi thay model, event/state, route hoặc DI, sửa nguồn rồi chạy codegen cần thiết.
- Không sửa tay generated file như `*.freezed.dart`, `*.g.dart`, `*.gr.dart`, `*.config.dart`, `*.gen.dart` hoặc output localization. Danh sách ignore có trong [.gitignore](.gitignore).
- Ưu tiên các script build đầy đủ của package trong `melos.yaml`. Nếu dùng codegen có filter, kiểm tra những output khác của package vẫn đủ trước khi build/test.
- Theo lint của repo; giữ quy ước import, tên file và tổ chức test của phần code đang sửa. Không thêm một bộ convention khác từ dự án mẫu.
- Xử lý vòng đời controller, subscription, timer, focus và tài nguyên native theo màn hình/tab/app thực tế; giữ state người dùng khi yêu cầu đòi hỏi.
- REST account session của Let's Play và guest membership theo phòng là cơ chế hiện có; không thay bằng Supabase JWT. Đọc `data/README.md` trước khi sửa auth hoặc credential.
- Không ghi token, mật khẩu, credential hoặc dữ liệu cá nhân thật vào log, fixture và tài liệu. Kiểm tra logger của base khi thêm Input/Output chứa dữ liệu nhạy cảm.
- Mock/fake để ở test hoặc luồng demo được xác định rõ. Không thêm dữ liệu giả vào production để che lỗi API hoặc làm như tính năng đã hoàn tất.

## 5. Yêu cầu mới phải có tài liệu để trao đổi backend

**Đây là yêu cầu bắt buộc của chủ repo.** Khi yêu cầu người dùng chưa có trong docs, AI phải tạo file Markdown mô tả rõ yêu cầu đó, không chỉ trả lời trong chat.

1. Trước khi triển khai, tìm trong `docs/` theo chức năng, thuật ngữ và API liên quan; đọc code client nếu cần.
2. Nếu yêu cầu chưa được tài liệu hóa, tạo `docs/requirements/YYYY-MM-DD-mo-ta-ngan.md`, dùng ngày thực tế và slug theo nội dung. Làm theo [hướng dẫn và mẫu](docs/requirements/README.md).
3. Nếu đã có tài liệu đúng yêu cầu đó, cập nhật phần thay đổi vào tài liệu phù hợp, dẫn nguồn cũ; không tạo nhiều bản mô tả mâu thuẫn. Nếu file chỉ là ghi chú sơ bộ, bổ sung bản yêu cầu Markdown có liên kết tới ghi chú.
4. Ghi đúng lời người dùng, hành vi mong muốn, hiện trạng có bằng chứng, tiêu chí chấp nhận, phần frontend và những gì cần backend hỗ trợ/xác nhận.
5. Yêu cầu chỉ liên quan frontend vẫn phải được ghi nếu chưa có trong docs; ghi rõ chưa xác định nhu cầu đổi backend hoặc không cần đổi theo bằng chứng hiện có.
6. API/payload/schema/mã lỗi do AI đề xuất phải gắn nhãn **Đề xuất — chờ backend xác nhận**. Không ghi thành hợp đồng đã có; không tự sửa `docs/API_DOCS.md` để biến đề xuất thành API được hỗ trợ.
7. Thiếu tài liệu không đồng nghĩa thiếu tính năng backend. Nêu đã kiểm tra nguồn nào và câu hỏi cụ thể cần đội backend trả lời.
8. Chỉ đổi trạng thái “backend đã xác nhận” khi có phản hồi/hợp đồng hoặc nguồn xác minh được dẫn lại. Không dùng dữ liệu giả để báo tích hợp xong.
9. Trong báo cáo cuối, đưa đường dẫn file yêu cầu, câu hỏi còn mở và phần cần backend xử lý. Tạo tài liệu không có nghĩa đã gửi cho đội backend; chỉ gửi ra ngoài khi người dùng yêu cầu.

Các file `docs/requirements/*.md` được cho phép theo dõi trong Git. Kiểm tra file mới không bị ignore và không chứa secret trước khi bàn giao.

## 6. Quy trình theo loại yêu cầu

- **Hỏi đáp/lập kế hoạch:** đọc nguồn, nêu bằng chứng và phần chưa rõ; không tự triển khai production code khi chỉ được hỏi kế hoạch.
- **Sửa/triển khai:** xác định phạm vi và tiêu chí chấp nhận, kiểm tra khoảng trống docs theo mục 5, đọc source/test liên quan, tìm chỗ tái sử dụng, sửa tối thiểu rồi xác minh.
- **Debug:** ghi bước tái hiện và log cần thiết đã che dữ liệu nhạy cảm; phân biệt nguyên nhân xác minh với giả thuyết. Nếu không tái hiện được, báo giới hạn và tìm thêm bằng chứng.
- **Review:** chỉ ra vấn đề có vị trí, tình huống gây lỗi và mức ảnh hưởng; không tự sửa/commit nếu chỉ được yêu cầu review.
- Trước khi ghi, xem Git status và thay đổi/unsaved buffer hiện có. Bảo toàn phần của người dùng; không reset, stage, commit hoặc push nếu chưa được yêu cầu.
- Khi có Android Studio MCP, dùng `studio_read_file` và write/replace tool để thấy buffer và giữ kiểm tra xung đột. Dùng tool tìm file/symbol/search của IDE; lệnh terminal đi qua `studio_run_shell_command`. Không dùng shell để ghi đè hoặc đọc source thay cho buffer của IDE.
- Khi tài liệu mẫu đòi hỏi bước ngoài phạm vi nhưng người dùng đã ủy quyền rõ công việc hiện tại, thực hiện đúng phạm vi đã được giao; không bắt người dùng duyệt lại những bước đã được cho phép.

## 7. Lệnh đã được repo khai báo

Lệnh bên dưới lấy từ `README.md`, `melos.yaml` và cấu hình chạy của base. Kiểm tra lại các nguồn này nếu repo đổi; việc liệt kê lệnh không có nghĩa lệnh đã được chạy trong task hiện tại.

| Mục đích | Thư mục chạy | Lệnh |
| --- | --- | --- |
| Setup Windows/fresh clone | Gốc repo | `./tools/setup.ps1` |
| Codegen các package theo thứ tự | Gốc repo | `dart run melos run build_all` |
| Codegen riêng app | Gốc repo | `dart run melos run build_app` |
| Codegen riêng domain | Gốc repo | `dart run melos run build_domain` |
| Codegen riêng data | Gốc repo | `dart run melos run build_data` |
| Codegen riêng shared | Gốc repo | `dart run melos run build_shared` |
| Sinh localization | Gốc repo | `dart run melos run l10n` |
| Test riêng app | Gốc repo | `dart run melos run test_app` |
| Test các package có test | Gốc repo | `dart run melos run test` |
| Analyze workspace Flutter | Gốc repo | `dart run melos exec --flutter -- "flutter analyze --no-pub --no-fatal-infos"` |
| Chạy Develop | `app/` | `flutter run --flavor develop --dart-define-from-file=../env/develop.env` |

- Test hẹp: chạy `flutter test` với đường dẫn test thực tế trong package tương ứng; mở rộng khi có thay đổi dùng chung hoặc rủi ro chưa được kiểm tra.
- Toolchain và hướng dẫn build ở `README.md`, manifest và cấu hình native. Không tự nâng Flutter, Gradle, AGP, dependency hoặc chạy `pub upgrade` chỉ để làm hết lỗi.
- File env thật, `pubspec_overrides.yaml`, generated code và build output có quy tắc ignore riêng. Không đưa secret vào file ví dụ hoặc commit output vốn được sinh tự động.
- Khi đổi dependency, kiểm tra lockfile đúng package; root và `app/pubspec.lock` là hai lockfile được base cho phép theo dõi.

## 8. Kiểm tra và báo cáo hoàn tất

- Chọn kiểm tra theo thay đổi: test logic/contract cho hành vi; widget/router test cho UI và navigation; thiết bị/emulator khi liên quan camera, permission hoặc rendering native.
- Với tài liệu thuần túy, kiểm tra nội dung, link/path, Git ignore và diff; không cần chạy Flutter test nếu không có thay đổi ứng dụng.
- Sau sửa, review correctness, security, performance, convention và reuse trong phạm vi diff. Không áp ngưỡng coverage hoặc quy định TDD chưa được repo/người dùng yêu cầu.
- Báo lệnh và kết quả thực tế: **đã chạy và pass / fail / chưa chạy / không chạy được**, kèm lý do nếu thiếu kiểm tra. Không lấy kết quả từ phiên trước làm kết quả của code mới.
- Chỉ tick hoàn thành trong checklist khi đã đáp ứng nội dung và kiểm tra liên quan. Nếu chỉ xong tài liệu hoặc còn phụ thuộc backend, ghi đúng trạng thái đó.
- Kết thúc bằng thay đổi chính, file liên quan, kết quả kiểm tra và giới hạn/câu hỏi còn mở. Trả lời và viết yêu cầu bằng tiếng Việt; giữ tên code, đường dẫn, lệnh và thuật ngữ kỹ thuật theo source.
