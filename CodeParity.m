clc; clear; close all;
rng('shuffle');

%% 1. KHOI TAO DU LIEU
m = 4;
k = 5;
p = 0.02;
maxTruyen = 10;

% Khoi tao ma tran du lieu nhi phan ngau nhien
D = randi([0 1],m,k);
fprintf('MA TRAN DU LIEU BAN DAU:\n');
disp(D);

%% 2. MA HOA PARITY 1D
C1 = [D, mod(sum(D,2),2)];
fprintf('\n========== MA HOA PARITY 1D ==========\n');
fprintf('Ma tran ma hoa 1D:\n');
disp(C1);

%% 3. CAC KICH BAN PARITY 1D
% Kich ban 1: loi 1 bit tai vi tri ngau nhien
E = zeros(size(C1));
r = randi(m);
c = randi(k);
E(r,c) = 1;
moPhong1D(C1,E,p,maxTruyen,'LOI 1 BIT');

% Kich ban 2: loi 2 bit cung hang ngau nhien
E = zeros(size(C1));
r = randi(m);
cols = randperm(k,2);
E(r,cols) = 1;
moPhong1D(C1,E,p,maxTruyen,'2 BIT CUNG HANG');

% Kich ban 3: 2 bit loi khac hang, khac cot
E = zeros(size(C1));
rows = randperm(m,2);
cols = randperm(k,2);
E(rows(1),cols(1)) = 1;
E(rows(2),cols(2)) = 1;
moPhong1D(C1,E,p,maxTruyen,'2 BIT KHAC HANG, KHAC COT');

% Kich ban 4: 3 bit loi tao thanh hinh chu L
E = zeros(size(C1));
rows = randperm(m,2);
cols = randperm(k,2);
cacDinh = [rows(1),cols(1);
           rows(1),cols(2);
           rows(2),cols(1);
           rows(2),cols(2)];
cacDinh(randi(4),:) = [];
for q = 1:3
    E(cacDinh(q,1),cacDinh(q,2)) = 1;
end
moPhong1D(C1,E,p,maxTruyen,'3 BIT HINH CHU L');

%% 4. MA HOA PARITY 2D
C2 = zeros(m+1,k+1);
C2(1:m,1:k) = D;
C2(1:m,k+1) = mod(sum(D,2),2);
C2(m+1,1:k) = mod(sum(D,1),2);
C2(m+1,k+1) = mod(sum(D(:)),2);

fprintf('\n========== MA HOA PARITY 2D ==========\n');
fprintf('Ma tran ma hoa 2D:\n');
disp(C2);

%% 5. CAC KICH BAN PARITY 2D
% Kich ban 1: loi 1 bit ngau nhien
E = zeros(size(C2));
E(randi(m),randi(k)) = 1;
moPhong2D(C2,E,p,maxTruyen,'LOI 1 BIT',true);

% Kich ban 2: loi 2 bit cung hang
E = zeros(size(C2));
r = randi(m);
cols = randperm(k,2);
E(r,cols) = 1;
moPhong2D(C2,E,p,maxTruyen,'2 BIT CUNG HANG',false);

% Kich ban 3: 2 bit loi khac hang, khac cot
E = zeros(size(C2));
rows = randperm(m,2);
cols = randperm(k,2);
E(rows(1),cols(1)) = 1;
E(rows(2),cols(2)) = 1;
moPhong2D(C2,E,p,maxTruyen,'2 BIT KHAC HANG, KHAC COT',false);

% Kich ban 4: 3 bit loi tao thanh hinh chu L
E = zeros(size(C2));
rows = randperm(m,2);
cols = randperm(k,2);
cacDinh = [rows(1),cols(1);
           rows(1),cols(2);
           rows(2),cols(1);
           rows(2),cols(2)];
cacDinh(randi(4),:) = [];
for q = 1:3
    E(cacDinh(q,1),cacDinh(q,2)) = 1;
end
moPhong2D(C2,E,p,maxTruyen,'3 BIT HINH CHU L',true);

% Kich ban 5: 4 bit loi tao thanh hinh chu nhat
E = zeros(size(C2));
rows = randperm(m,2);
cols = randperm(k,2);
E(rows(1),cols(1)) = 1;
E(rows(1),cols(2)) = 1;
E(rows(2),cols(1)) = 1;
E(rows(2),cols(2)) = 1;
moPhong2D(C2,E,p,maxTruyen,'4 BIT HINH CHU NHAT',false);

%% CAC HAM PHU
function moPhong1D(C,E,p,maxTruyen,caseName)
    fprintf('\n========== PARITY 1D: %s ==========\n',caseName);
    fprintf('Ma tran loi:\n'); disp(E);

    Y = xor(C,E);
    S = mod(sum(Y,2),2);
    fprintf('Ma tran nhan:\n'); disp(double(Y));
    fprintf('Syndrome hang:\n'); disp(S.');

    if ~any(S)
        fprintf('Syndrome = 0: Parity 1D khong phat hien loi.\n');
        fprintf('Khong the tu ket luan du lieu dung.\n');
        fprintf('So bit sai thuc te: %d\n',nnz(xor(Y,C)));
        return;
    end

    % Gui NAK va truyen lai qua kenh BSC
    for t = 1:maxTruyen
        fprintf('\nNAK: Yeu cau truyen lai lan %d.\n',t);
        ETruyen = rand(size(C)) < p;
        Y = xor(C,ETruyen);

        fprintf('Ma tran nhan trong lan truyen lai %d:\n',t);
        disp(double(Y));
        S = mod(sum(Y,2),2);
        fprintf('Syndrome hang sau truyen lai:\n'); disp(S.');

        if ~any(S)
            fprintf('Syndrome = 0: Khoi thu gui ACK, chap nhan khung.\n');
            break;
        else
            fprintf('Van phat hien loi: tiep tuc gui NAK.\n');
        end
    end

    fprintf('So bit sai thuc te con lai: %d\n',nnz(xor(Y,C)));
end

function moPhong2D(C,E,p,maxTruyen,caseName,allowFEC)
    fprintf('\n========== PARITY 2D: %s ==========\n',caseName);
    fprintf('Ma tran loi:\n'); disp(E);

    Y = xor(C,E);
    Sr = mod(sum(Y,2),2);
    Sc = mod(sum(Y,1),2);

    fprintf('Ma tran nhan:\n'); disp(double(Y));
    fprintf('Syndrome hang:\n'); disp(Sr.');
    fprintf('Syndrome cot:\n'); disp(Sc);

    rowsBad = find(Sr);
    colsBad = find(Sc);

    % Xac dinh va sua bit loi bang FEC
    if allowFEC && isscalar(rowsBad) && isscalar(colsBad)
        i = rowsBad;
        j = colsBad;
        fprintf('Vi tri bit loi: hang %d, cot %d\n',i,j);

        Y(i,j) = ~Y(i,j);
        Sr = mod(sum(Y,2),2);
        Sc = mod(sum(Y,1),2);

        fprintf('Ma tran sau khi sua FEC:\n'); disp(double(Y));
        fprintf('Syndrome hang sau FEC:\n'); disp(Sr.');
        fprintf('Syndrome cot sau FEC:\n'); disp(Sc);

        if ~any(Sr) && ~any(Sc)
            if strcmp(caseName,'3 BIT HINH CHU L')
                fprintf('Syndrome bang 0 sau khi dao bit, nhung du lieu van bi sai.\n');
            else
                fprintf('FEC: Sua xong, Syndrome bang 0.\n');
            end
        else
            fprintf('FEC khong thanh cong: gui NAK.\n');
            Y = Truyen2D(C,p,maxTruyen);
        end

    elseif ~any(Sr) && ~any(Sc)
        fprintf('Syndrome = 0: Khong phat hien duoc loi, khoi thu chap nhan (ACK).\n');

    else
        fprintf('Phat hien loi nhieu bit.\n');
        Y = Truyen2D(C,p,maxTruyen);
    end

    fprintf('Ma tran cuoi cung tai khoi thu:\n'); disp(double(Y));
    fprintf('So bit sai thuc te con lai: %d\n',nnz(xor(Y,C)));
end

function Y = Truyen2D(C,p,maxTruyen)
    Y = C;

    for t = 1:maxTruyen
        fprintf('\nNAK: Khoi phat truyen lai lan %d.\n',t);
        ETruyen = rand(size(C)) < p;
        Y = xor(C,ETruyen);

        fprintf('Ma tran truyen lai lan %d:\n',t);
        disp(double(Y));

        Sr = mod(sum(Y,2),2);
        Sc = mod(sum(Y,1),2);
        fprintf('Syndrome hang:\n'); disp(Sr.');
        fprintf('Syndrome cot:\n'); disp(Sc);

        if ~any(Sr) && ~any(Sc)
            fprintf('Syndrome bang 0: Khoi thu gui ACK.\n');
            return;
        else
            fprintf('Van con Syndrome khac 0: Gui NAK.\n');
        end
    end

    fprintf('Da het so lan truyen lai toi da; chua nhan duoc khung co Syndrome bang 0.\n');
end
