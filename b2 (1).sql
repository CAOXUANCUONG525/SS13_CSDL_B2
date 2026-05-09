-- phần a: phân tích
DELIMITER //

create trigger preventstatusrevert
before update on appointments
for each row
begin
    -- lỗi logic: dùng new.status nên chặn luôn cả cập nhật hợp lệ
    if new.status='completed' then
        signal sqlstate '45000'
        set message_text='loi: khong duoc phep thao tac tren lich kham nay!';
    end if;
end //

DELIMITER ;

-- thử cập nhật lịch khám từ pending sang completed
update appointments
set status='completed'
where appointment_id=104;

-- giải thích
-- phải dùng old.status vì cần kiểm tra trạng thái trước khi update
-- nếu trạng thái cũ đã là completed thì mới chặn cập nhật

-- phần b: sửa chữa mã nguồn

-- xóa trigger cũ
drop trigger if exists preventstatusrevert;

DELIMITER //

create trigger preventstatusrevert
before update on appointments
for each row
begin
    -- nếu lịch khám trước đó đã completed thì không cho phép thay đổi
    if old.status='completed' then
        signal sqlstate '45000'
        set message_text='loi: khong duoc thay doi lich kham da completed!';
    end if;
end //

DELIMITER ;

-- kiểm thử trigger mới

-- hợp lệ: pending sang completed
update appointments
set status='completed'
where appointment_id=104;

-- bị chặn: completed sang cancelled
update appointments
set status='cancelled'
where appointment_id=104;