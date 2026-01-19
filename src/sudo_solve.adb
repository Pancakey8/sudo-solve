with Ada.Command_Line;
with Ada.Streams.Stream_IO;
with Ada.Text_IO;
with Solver;

procedure Sudo_Solve is
   B      : Solver.Board := [others => [others => 0]];
   Rows   : constant Positive := Solver.Board'Length (1);
   Cols   : constant Positive := Solver.Board'Length (2);
   Cursor : Positive := 1;
begin
   if Ada.Command_Line.Argument_Count < 1 then
      Ada.Text_IO.Put_Line ("Usage: sudo_solve <input.txt>");
      Ada.Text_IO.Put_Line ("- Expecting input of digits in row-major order");
      Ada.Text_IO.Put_Line ("- Dots should be used for empty slots");
      Ada.Text_IO.Put_Line ("- Extra fluff is ignored");
      return;
   end if;
   declare
      F : Ada.Streams.Stream_IO.File_Type;
      S : Ada.Streams.Stream_IO.Stream_Access;
      C : Character;
   begin
      Ada.Streams.Stream_IO.Open
        (F,
         Mode => Ada.Streams.Stream_IO.In_File,
         Name => Ada.Command_Line.Argument (1));
      S := Ada.Streams.Stream_IO.Stream (F);
      while not Ada.Streams.Stream_IO.End_Of_File (F) loop
         exit when Cursor not in 1 .. Cols * Rows;
         Character'Read (S, C);
         if C in '1' .. '9' then
            B ((Cursor - 1) / Cols + 1, (Cursor - 1) mod Cols + 1) :=
              Solver.Cell (Character'Pos (C) - Character'Pos ('0'));
            Cursor := Cursor + 1;
         elsif C = '.' or else C = '0' then
            B ((Cursor - 1) / Cols + 1, (Cursor - 1) mod Cols + 1) := 0;
            Cursor := Cursor + 1;
         end if;
      end loop;
      if Cursor <= Cols * Rows then
         Ada.Text_IO.Put_Line
           ("Error: Booard wasn't filled. Ensure all 81 slots are provided,"
            & " empty '.' or number '0-9'");
         return;
      end if;
      Ada.Text_IO.Put_Line ("Got board:");
      Solver.Print_Board (B);
      declare
         S : Boolean;
      begin
         S := Solver.Solve (B);
         if S then
            Ada.Text_IO.Put_Line ("Found solution:");
            Solver.Print_Board (B);
         else
            Ada.Text_IO.Put_Line ("No solutions");
         end if;
      end;
   end;
end Sudo_Solve;
