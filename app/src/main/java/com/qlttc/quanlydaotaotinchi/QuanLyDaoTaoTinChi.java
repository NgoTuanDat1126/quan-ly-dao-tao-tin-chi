package com.qlttc.quanlydaotaotinchi;

import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import javax.swing.table.TableRowSorter;
import javax.swing.table.TableModel;
import java.util.regex.Pattern;
import java.util.ArrayList;
import java.util.List;
import java.awt.*;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.concurrent.Callable;
import java.util.function.Consumer;

@SuppressWarnings("serial")
public class QuanLyDaoTaoTinChi extends JFrame {
    private final JLabel status=new JLabel(" ");
    private final JPanel body=new JPanel(new BorderLayout(8,12));
    
    private boolean busy;

    public static void main(String[] args){
        SwingUtilities.invokeLater(()->new QuanLyDaoTaoTinChi().setVisible(true));
    }
    public QuanLyDaoTaoTinChi(){
        super("Quản lý đào tạo tín chỉ");
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        body.setBorder(BorderFactory.createEmptyBorder(20,24,20,24));
        add(body);add(status,BorderLayout.SOUTH);
        status.setBorder(BorderFactory.createEmptyBorder(8,24,14,24));
        login();
    }
    private JButton button(String title,Runnable action){
        JButton b=new JButton(title);
        b.addActionListener(e->{if(!busy) action.run();});
        return b;
    }
    private static JPanel bar(Component... items){
        JPanel p=new JPanel(new FlowLayout(FlowLayout.LEFT,8,6));
        for(Component c:items)p.add(c);
        return p;
    }
    private static JLabel heading(String text){
        JLabel h=new JLabel(text);
        h.setForeground(new Color(18,75,104));
        h.setFont(h.getFont().deriveFont(Font.BOLD,22f));
        return h;
    }
    private void login(){
        body.removeAll();status.setText(" ");
        var name=new JTextField();var password=new JPasswordField();
        var enter=button("Đăng nhập",()->{
            String user=name.getText().trim();char[] secret=password.getPassword();
            password.setText("");
            run(()->Service.login(new Dao(),user,secret),this::home);
        });
        JPanel p=new JPanel(new GridLayout(5,1,6,6));
        for(Component c:new Component[]{new JLabel("Tên đăng nhập"),name,new JLabel("Mật khẩu"),password,enter})p.add(c);
        body.add(heading("Đào tạo tín chỉ"),BorderLayout.NORTH);body.add(p);
        getRootPane().setDefaultButton(enter);
        setSize(500,390);setLocationRelativeTo(null);body.revalidate();body.repaint();
    }
    private void setControls(Container c,boolean enabled){
        for(Component child:c.getComponents()){
            child.setEnabled(enabled);
            if(child instanceof Container nested)setControls(nested,enabled);
        }
    }
    private <T> void run(Callable<T> job,Consumer<T> ok){
        if(busy)return;
        busy=true;setControls(body,false);status.setText("Đang xử lý…");
        setCursor(Cursor.getPredefinedCursor(Cursor.WAIT_CURSOR));
        new SwingWorker<T,Void>(){
            protected T doInBackground()throws Exception{return job.call();}
            protected void done(){
                busy=false;setControls(body,true);setCursor(Cursor.getDefaultCursor());
                try{T value=get();status.setText("Đã hoàn tất.");ok.accept(value);}
                catch(Exception ex){
                    Throwable x=ex.getCause()==null?ex:ex.getCause();
                    status.setText(message(x));
                }
            }
        }.execute();
    }
    static String message(Throwable x){
        if(x instanceof IllegalArgumentException)return x.getMessage();
        if(!(x instanceof SQLException e))return "Thao tác thất bại. Vui lòng kiểm tra lại.";
        return switch(e.getErrorCode()){
            case 53990,229 -> "Sai cơ sở dữ liệu hoặc quyền ứng dụng không phù hợp.";
            case 51004,51005 -> "Lớp chưa mở hoặc ngoài hạn đăng ký.";
            case 51006 -> "Bạn đã đăng ký lớp này.";
            case 51007 -> "Lớp đã hết chỗ.";
            case 51008 -> "Trùng lịch với lớp đã đăng ký.";
            case 51010 -> "Chưa đạt đủ học phần tiên quyết.";
            case 51013,51014,51015 -> "Không thể hủy. Kiểm tra chủ sở hữu, hạn hủy và hóa đơn.";
            case 51105 -> "Đã có hóa đơn cho sinh viên trong kỳ này.";
            case 51106 -> "Chưa có đăng ký hợp lệ trong kỳ.";
            case 51107 -> "Thiếu đơn giá học phí.";
            case 51112,51116 -> "Hóa đơn không còn chờ thanh toán.";
            case 51114 -> "Phải thanh toán đúng toàn bộ số tiền.";
            case 51304 -> "Điểm không hợp lệ.";
            case 51301,51302,51303,51305,51306,51307 -> "Không có quyền hoặc bản ghi không còn hiệu lực.";
            case 0,18456 -> "Kiểm tra kết nối SQL, chứng chỉ và tài khoản.";
            default -> "SQL "+e.getErrorCode()+". Tải lại dữ liệu trước khi thử lại.";
        };
    }

    private static String label(String name){
        return switch(name){
            case "MaLopTinChi" -> "Mã lớp"; case "MaHocKy" -> "Mã học kỳ";
            case "TenNamHoc" -> "Năm học"; case "TenHocKy" -> "Học kỳ";
            case "MaHocPhanCode" -> "Mã học phần"; case "TenHocPhan" -> "Học phần";
            case "MaNhom" -> "Nhóm"; case "SoTinChi" -> "Tín chỉ";
            case "TenGiangVien" -> "Giảng viên"; case "SoChoConLai" -> "Chỗ trống";
            case "TrangThai" -> "Trạng thái"; case "MaDangKy" -> "Mã ĐK cá nhân";
            case "DiemTongKet" -> "Điểm tổng kết"; case "MaSinhVienCode" -> "Mã sinh viên";
            case "HoTen" -> "Họ tên"; case "TenDangNhap" -> "Tài khoản"; case "MaHoaDon" -> "Mã hóa đơn";
            case "MaSinhVien" -> "ID sinh viên"; case "NgayLap" -> "Ngày lập";
            case "HanThanhToan" -> "Hạn thanh toán"; case "TongTien" -> "Tổng (đ)";
            case "SoTinChiTinhPhi" -> "Tín chỉ tính phí"; case "DonGiaApDung" -> "Đơn giá";
            case "ThanhTien" -> "Thành tiền"; default -> name;
        };
    }
    private final class Grid extends JTable {
        private final DisplayCodes codes;
        private final boolean personalRegistrations, classCatalog;
        private boolean showBenchmark=false;
        private String filterText="";
        private Rows raw=new Rows(List.of(),List.of());
        Grid(DisplayCodes codes,boolean personalRegistrations,boolean classCatalog){
            this.codes=codes;this.personalRegistrations=personalRegistrations;this.classCatalog=classCatalog;
            setSelectionMode(ListSelectionModel.SINGLE_SELECTION);setRowHeight(27);
            setAutoCreateRowSorter(true);setFillsViewportHeight(true);getTableHeader().setReorderingAllowed(false);
            if(personalRegistrations)setToolTipText("Mã ĐK cá nhân là thứ tự đăng ký của sinh viên; ID gốc vẫn dùng khi thao tác.");
        }
        void showRows(Rows rows){
            raw=rows;
            Rows shown=codes.present(rows,personalRegistrations);
            setModel(new DefaultTableModel(shown.data().toArray(Object[][]::new),shown.headers().stream().map(QuanLyDaoTaoTinChi::label).toArray()){
                public boolean isCellEditable(int r,int c){return false;}
            });
            for(int i=0;i<getColumnCount();i++)getColumnModel().getColumn(i).setPreferredWidth(125);
            setAutoResizeMode(getColumnCount()>7?AUTO_RESIZE_OFF:AUTO_RESIZE_ALL_COLUMNS);
            filter(filterText);
        }
        void setShowBenchmark(boolean show){showBenchmark=show;filter(filterText);}
        @SuppressWarnings("unchecked")
        void filter(String value){
            filterText=value.trim();
            if(getRowSorter() instanceof TableRowSorter<?> sorter){
                List<RowFilter<TableModel,Integer>> rules=new ArrayList<>();
                if(!filterText.isEmpty())rules.add(RowFilter.regexFilter("(?i)"+Pattern.quote(filterText)));
                if(classCatalog&&!showBenchmark)rules.add(new RowFilter<>(){
                    public boolean include(Entry<? extends TableModel,? extends Integer> entry){
                        return !DisplayCodes.isBenchmark(raw,entry.getIdentifier());
                    }
                });
                ((TableRowSorter<TableModel>)sorter).setRowFilter(rules.isEmpty()?null:RowFilter.andFilter(rules));
            }
        }
        boolean chosen(){if(getSelectedRow()>=0)return true;status.setText("Hãy chọn một dòng trước.");return false;}
        // Action handlers use the untouched database values, never display codes or view row numbers.
        Object val(int i){return raw.data().get(convertRowIndexToModel(getSelectedRow()))[i];}
        int id(){return ((Number)val(0)).intValue();}
        void clear(){raw=new Rows(List.of(),List.of());setModel(new DefaultTableModel());}
    }
    private void home(Service s){
        getRootPane().setDefaultButton(null);body.removeAll();
        var tabs=new JTabbedPane();
        var codes=new DisplayCodes();
        var classes=new Grid(codes,false,true);var lower=new Grid(codes,s.role.equals("SINH_VIEN"),false);
        boolean student=s.role.equals("SINH_VIEN"),teacher=s.role.equals("GIANG_VIEN");
        String title=student?"Sinh viên":teacher?"Giảng viên":"Quản trị viên";
        body.add(bar(heading(title+" - "+(s.role.equals("QUAN_TRI")?s.displayCode:s.displayName+" ("+s.displayCode+")")),button("Đăng xuất",this::login)),BorderLayout.NORTH);
        JPanel panel=new JPanel(new BorderLayout());
        var split=new JSplitPane(JSplitPane.VERTICAL_SPLIT,new JScrollPane(classes),new JScrollPane(lower));
        split.setResizeWeight(.55);panel.add(split);
        Runnable roster=()->{
            if(!classes.chosen())return;
            int id=classes.id();
            lower.clear();
            run(()->s.roster(id),r->{
                lower.showRows(r);
                if(r.data().isEmpty())status.setText("Lớp chưa có sinh viên đăng ký đang hoạt động.");
                else status.setText("Chọn sinh viên ở bảng dưới rồi nhấn Nhập điểm.");
            });
        };
        Runnable refresh=()->run(()->{
            Rows primary=s.classes();
            return new Rows[]{primary,student?s.mine():teacher?null:s.find("",classes.showBenchmark),teacher?s.catalog():primary};
        },r->{
            codes.load(r[2]);classes.showRows(r[0]);
            if(!teacher)lower.showRows(r[1]);else{
                lower.clear();
                if(classes.getRowCount()==1)classes.setRowSelectionInterval(0,0);
                else status.setText("Chọn lớp phụ trách để xem sinh viên.");
            }
            if(!student&&!teacher)status.setText("Bảng dưới: tối đa 50 sinh viên; tìm theo mã SV hoặc tài khoản.");
        });
        JTextField classFilter=new JTextField(10);
        JPanel actions=bar(button("Tải lại",refresh),new JLabel("Lọc lớp"),classFilter,
            button("Lọc",()->classes.filter(classFilter.getText())),button("Bỏ lọc",()->{classFilter.setText("");classes.filter("");}));
        var benchmark=new JCheckBox("Hiện benchmark");
        benchmark.addActionListener(e->classes.setShowBenchmark(benchmark.isSelected()));
        actions.add(benchmark);
        if(student){
            actions.add(button("Đăng ký lớp phía trên",()->{
                if(classes.chosen()){int id=classes.id();write(()->s.enroll(id),refresh);}
            }));
            actions.add(button("Hủy đăng ký phía dưới",()->{
                if(lower.chosen()&&confirm("Hủy đăng ký đã chọn?")){int id=lower.id();write(()->s.cancel(id),refresh);}
            }));
        }else if(teacher){
            actions.add(button("Xem danh sách lớp",roster));
            classes.getSelectionModel().addListSelectionListener(e->{
                if(e.getValueIsAdjusting()||busy)return;
                lower.clear();
                if(classes.getSelectedRow()>=0)roster.run();
            });
            actions.add(button("Nhập điểm",()->{
                if(!classes.chosen()||!lower.chosen())return;
                int id=lower.id(),section=classes.id();
                String input=JOptionPane.showInputDialog(this,"Điểm 0–10 cho "+lower.val(1));
                if(input==null)return;
                try{var score=new BigDecimal(input.trim().replace(',','.'));
                    write(()->s.grade(id,score),()->run(()->s.roster(section),lower::showRows));}
                catch(NumberFormatException ex){status.setText("Hãy nhập điểm bằng số.");}
            }));
        }else if(s.role.equals("QUAN_TRI")){
            JTextField code=new JTextField(12);
            actions.add(new JLabel("Mã SV / tài khoản"));actions.add(code);
            Runnable search=()->{
                String key=code.getText().trim();lower.clear();
                run(()->s.find(key,benchmark.isSelected()),r->{lower.showRows(r);status.setText(r.data().isEmpty()?"Không tìm thấy sinh viên.":"Tìm thấy "+r.data().size()+" sinh viên (tối đa 50).");});
            };
            actions.add(button("Tìm",search));
            code.addActionListener(e->{if(!busy)search.run();});
            benchmark.addActionListener(e->{if(!busy)search.run();});
            actions.add(button("Lập hóa đơn",()->{
                if(classes.chosen()&&lower.chosen()){
                    int term=(int)classes.val(1),sv=lower.id();
                    if(confirm("Lập hóa đơn cho "+lower.val(1)+" · "+classes.val(3)+" · "+classes.val(2)+"?"))
                        write(()->s.issue(sv,term),()->tabs.setSelectedIndex(1));
                }
            }));
        }else{login();return;}
        panel.add(actions,BorderLayout.NORTH);
        tabs.addTab(student?"Lớp mở và đăng ký / điểm":teacher?"Lớp phụ trách và điểm":"Chọn kỳ theo lớp và sinh viên",panel);
        if(!teacher)billing(tabs,s,codes);
        body.add(tabs);setSize(1130,720);setLocationRelativeTo(null);body.revalidate();body.repaint();refresh.run();
    }
    interface Change{void apply()throws SQLException;}
    private boolean confirm(String question){return JOptionPane.showConfirmDialog(this,question,"Xác nhận",JOptionPane.YES_NO_OPTION)==0;}
    private void write(Change job,Runnable refresh){run(()->{job.apply();return true;},v->refresh.run());}
    private void billing(JTabbedPane tabs,Service s,DisplayCodes codes){
        Grid bills=new Grid(codes,false,false),detail=new Grid(codes,false,false);
        var p=new JPanel(new BorderLayout());
        Runnable refresh=()->{detail.clear();run(s::bills,bills::showRows);};
        var actions=bar(button("Tải hóa đơn",refresh),button("Xem chi tiết",()->{
            if(bills.chosen()){int id=bills.id();run(()->s.detail(id),detail::showRows);}
        }));
        bills.getSelectionModel().addListSelectionListener(e->detail.clear());
        if(s.role.equals("QUAN_TRI")){
            var method=new JComboBox<>(new String[]{"Tiền mặt","Chuyển khoản"});
            actions.add(method);actions.add(button("Ghi nhận thanh toán",()->{
                if(!bills.chosen())return;
                if(!"CHUA_THANH_TOAN".equals(bills.val(7))){status.setText("Hóa đơn không còn chờ thanh toán.");return;}
                int id=bills.id();var amount=(BigDecimal)bills.val(6);String m=(String)method.getSelectedItem();
                if(confirm("Đã nhận đủ "+DisplayCodes.money(amount)+" cho hóa đơn "+id+" qua "+m+"?"))
                    write(()->s.pay(id,amount,m),refresh);
            }));
        }
        p.add(actions,BorderLayout.NORTH);
        var split=new JSplitPane(JSplitPane.VERTICAL_SPLIT,new JScrollPane(bills),new JScrollPane(detail));
        split.setResizeWeight(.55);p.add(split);tabs.addTab("Học phí",p);
        tabs.addChangeListener(e->{if(tabs.getSelectedComponent()==p)refresh.run();});
    }
}

