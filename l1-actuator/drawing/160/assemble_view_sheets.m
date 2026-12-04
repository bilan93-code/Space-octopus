% Export these native pages from the 160 folder. For the merge, put this script
% in a clean folder with both PDFs in export/ and run runmat --offline assemble_view_sheets.m.
% A clean staging folder avoids the runtime packaging the full STEP/GLB collection.
% runmat design export actuator_160_views.drawing --format pdf --sheet 1 --out export --root /workspace/l1-actuator
% runmat design export actuator_160_views.drawing --format pdf --sheet 2 --out export --root /workspace/l1-actuator
% Bundle the two RunMat vector outputs without changing their page streams.
header='<< /Type /Page /Parent 2 0 R /MediaBox [0 0 1190.551 841.890] /Resources << /Font << /F1 3 0 R >> >> /Contents ';
font='<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>';
base={'<< /Type /Catalog /Pages 2 0 R >>','<< /Type /Pages /Count 2 /Kids [4 0 R 6 0 R] >>',font};
location=zeros(1,7);
out=fopen('actuator_160_views.pdf','wb'); assert(out>=0);
filehead=sprintf('%%PDF-1.4\n'); fprintf(out,'%s',filehead); offset=length(filehead);
for k=1:3
    location(k)=offset;
    rec=sprintf('%d 0 obj\n%s\nendobj\n',k,base{k}); fprintf(out,'%s',rec); offset=offset+length(rec);
end
for n=1:2
    src=fopen(sprintf('export/actuator_160_views-%d.pdf',n),'rb'); assert(src>=0);
    fread(src,15,'uint8'); % skip the binary format marker of the native PDF writer
    saw_font=false; saw_page=false; count=0; line='';
    while ~strcmp(line,'stream')
        line=fgetl(src); assert(ischar(line));
        saw_font=saw_font || strcmp(line,font);
        saw_page=saw_page || strcmp(line,[header '5 0 R >>']);
        if strncmp(line,'<< /Length ',11)
            count=sscanf(line,'<< /Length %d >>');
        end
    end
    assert(saw_font && saw_page && count>0);
    page_id=2*n+2; stream_id=page_id+1;
    location(page_id)=offset;
    rec=sprintf('%d 0 obj\n%s%d 0 R >>\nendobj\n',page_id,header,stream_id); fprintf(out,'%s',rec); offset=offset+length(rec);
    location(stream_id)=offset;
    rec=sprintf('%d 0 obj\n<< /Length %d >>\nstream\n',stream_id,count); fprintf(out,'%s',rec); offset=offset+length(rec)+count;
    while count>0
        part=fread(src,min(2048,count),'uint8=>uint8');
        assert(numel(part)>0 && fwrite(out,part,'uint8')==numel(part));
        count=count-numel(part);
    end
    assert(strcmp(fgetl(src),'endstream'));
    fclose(src); rec=sprintf('endstream\nendobj\n'); fprintf(out,'%s',rec); offset=offset+length(rec);
end
xref_offset=offset; fprintf(out,'xref\n0 8\n0000000000 65535 f \n');
for k=1:numel(location)
    fprintf(out,'%010d 00000 n \n',location(k));
end
fprintf(out,'trailer\n<< /Size 8 /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n',xref_offset); assert(fclose(out)==0);
