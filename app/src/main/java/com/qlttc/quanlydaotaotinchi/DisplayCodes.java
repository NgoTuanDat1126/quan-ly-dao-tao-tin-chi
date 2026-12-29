package com.qlttc.quanlydaotaotinchi;

import java.util.*;

/** Presentation only: keep actual SQL IDs in the original Rows used by write actions. */
final class DisplayCodes {
    private final Map<Integer,String> classes=new HashMap<>(),terms=new HashMap<>();
    private static int index(Rows rows,String name){return rows.headers().indexOf(name);}
    private static Integer number(Object x){return x instanceof Number n?n.intValue():null;}
    private static String code(Map<Integer,String> map,Object value){
        Integer id=number(value);
        return id==null?Objects.toString(value,""):map.getOrDefault(id,"ID "+id);
    }
    void load(Rows catalog){
        classes.clear();terms.clear();
        int cl=index(catalog,"MaLopTinChi"),term=index(catalog,"MaHocKy"),
            group=index(catalog,"MaNhom"),name=index(catalog,"TenHocKy");
        if(cl<0||term<0||group<0||name<0)return;
        for(Object[] row:catalog.data()){
            if(number(row[cl])!=null&&row[group]!=null)classes.put(number(row[cl]),row[group].toString());
            if(number(row[term])!=null&&row[name]!=null)terms.put(number(row[term]),row[name].toString());
        }
    }
    static boolean isBenchmark(Rows rows,int i){
        int c=index(rows,"MaNhom");
        return c>=0&&i>=0&&i<rows.data().size()&&
            Objects.toString(rows.data().get(i)[c],"").startsWith("SEED-BENCH-");
    }
    Rows present(Rows rows,boolean personal){
        int cl=index(rows,"MaLopTinChi"),term=index(rows,"MaHocKy"),reg=index(rows,"MaDangKy"),
            sv=index(rows,"MaSinhVienCode"),group=index(rows,"MaNhom"),name=index(rows,"TenHocKy");
        Map<Integer,String> attempts=new HashMap<>();
        if(personal&&reg>=0){
            var ids=rows.data().stream().map(r->number(r[reg])).filter(Objects::nonNull).distinct().sorted().toList();
            for(int i=0;i<ids.size();i++)attempts.put(ids.get(i),String.format(Locale.ROOT,"DK%03d",i+1));
        }
        List<Integer> visible=new ArrayList<>();
        for(int i=0;i<rows.headers().size();i++){
            String h=rows.headers().get(i);
            if((i==group&&cl>=0)||(i==name&&term>=0)||(i==reg&&!personal)||
               (h.equals("MaSinhVien")&&sv>=0))continue;
            visible.add(i);
        }
        List<String> headers=visible.stream().map(rows.headers()::get).toList();
        List<Object[]> data=new ArrayList<>();
        for(Object[] r:rows.data()){
            Object[] shown=new Object[visible.size()];
            for(int j=0;j<visible.size();j++){
                int i=visible.get(j);
                Object v=r[i];
                if(i==cl)v=group>=0&&r[group]!=null?r[group]:code(classes,v);
                else if(i==term)v=name>=0&&r[name]!=null?r[name]:code(terms,v);
                else if(i==reg&&personal)v=attempts.getOrDefault(number(v),"ID "+v);
                shown[j]=v;
            }
            data.add(shown);
        }
        return new Rows(headers,data);
    }
}
