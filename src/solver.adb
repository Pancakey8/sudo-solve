with Ada.Streams;
with Ada.Strings;
with Ada.Strings.Unbounded;
with Ada.Synchronous_Task_Control;
with Ada.Text_IO;

package body Solver
  with SPARK_Mode
is
   function Is_Valid (B : Board) return Boolean is
      type Seen_Array is array (Positive range 1 .. 9) of Boolean;

      function Rows_Valid (B : Board) return Boolean
      with Pre => Board_Initialized (B)
      is
         Seen : Seen_Array;
      begin
         for R in B'Range (1) loop
            Seen := [others => False];
            for C in B'Range (2) loop
               pragma Loop_Invariant (Board_Initialized (B));
               pragma Assert (B (R, C) in Cell'Range);
               if B (R, C) /= 0 then
                  if Seen (Positive (B (R, C))) then
                     return False;
                  end if;
                  Seen (Positive (B (R, C))) := True;
               end if;
            end loop;
         end loop;
         return True;
      end Rows_Valid;

      function Columns_Valid (B : Board) return Boolean
      with Pre => Board_Initialized (B)
      is
         Seen : Seen_Array;
      begin
         for C in B'Range (2) loop
            Seen := [others => False];
            for R in B'Range (1) loop
               pragma Loop_Invariant (Board_Initialized (B));
               pragma Assert (B (R, C) in Cell'Range);
               if B (R, C) /= 0 then
                  if Seen (Positive (B (R, C))) then
                     return False;
                  end if;
                  Seen (Positive (B (R, C))) := True;
               end if;
            end loop;
         end loop;
         return True;
      end Columns_Valid;

      function Rooms_Valid (B : Board) return Boolean
      with Pre => Board_Initialized (B)
      is
         Seen : Seen_Array;
      begin
         for Row_Start in 0 .. 2 loop
            for Col_Start in 0 .. 2 loop
               Seen := [others => False];
               for I in 1 .. 3 loop
                  for J in 1 .. 3 loop
                     pragma Loop_Invariant (Board_Initialized (B));
                     declare
                        R : constant Board_Index := Row_Start * 3 + I;
                        C : constant Board_Index := Col_Start * 3 + J;
                     begin
                        pragma Assert (B (R, C) in Cell'Range);
                        if B (R, C) /= 0 then
                           if Seen (Positive (B (R, C))) then
                              return False;
                           end if;
                           Seen (Positive (B (R, C))) := True;
                        end if;
                     end;
                  end loop;
               end loop;
            end loop;
         end loop;
         return True;
      end Rooms_Valid;
   begin
      return
        Rows_Valid (B) and then Columns_Valid (B) and then Rooms_Valid (B);
   end Is_Valid;

   function Solve (B : in out Board) return Boolean is
      function Find_Empty (B : Board; Row, Col : out Positive) return Boolean
      with
        Side_Effects,
        Post =>
          Row in Board_Index'Range
          and then Col in Board_Index'Range
          and then (if Find_Empty'Result
                    then B (Row, Col) = 0
                    else Board_All_Filled (B))
      is
      begin
         for I in B'Range (1) loop
            for J in B'Range (2) loop
               if B (I, J) = 0 then
                  Row := I;
                  Col := J;
                  return True;
               end if;
            end loop;
         end loop;
         Row := 1;
         Col := 1;
         return False;
      end Find_Empty;

      Row, Col   : Positive;
      Have_Empty : Boolean;
   begin
      Have_Empty := Find_Empty (B, Row, Col);
      if not Have_Empty then
         pragma Assert (Board_All_Filled (B));
         return True;
      end if;

      for V in 1 .. 9 loop
         B (Row, Col) := Cell (V);
         if Is_Valid (B) then
            declare
               S : Boolean;
            begin
               S := Solve (B);
               if S then
                  pragma Assert (Board_All_Filled (B));
                  return True;
               else
                  B (Row, Col) := 0;
               end if;
            end;
         else
            B (Row, Col) := 0;
         end if;
      end loop;

      return False;
   end Solve;

   procedure Print_Board (B : Board) with SPARK_Mode => Off is
   begin
      for Col in B'Range (1) loop
         declare
            Line : Ada.Strings.Unbounded.Unbounded_String :=
              Ada.Strings.Unbounded.Null_Unbounded_String;
         begin
            for Row in B'Range (2) loop
               if B (Col, Row) = 0 then
                  Ada.Strings.Unbounded.Append (Line, " .");
               else
                  Ada.Strings.Unbounded.Append (Line, B (Col, Row)'Image);
               end if;
               if Row mod 3 = 0 and then Row /= B'Last (2) then
                  Ada.Strings.Unbounded.Append (Line, " |");
               end if;
            end loop;
            Ada.Text_IO.Put_Line (Ada.Strings.Unbounded.To_String (Line));
            if Col mod 3 = 0 and then Col /= B'Last (1) then
               for I in 1 .. Ada.Strings.Unbounded.Length (Line) loop
                  Ada.Strings.Unbounded.Replace_Element (Line, I, '-');
               end loop;
               Ada.Text_IO.Put_Line (Ada.Strings.Unbounded.To_String (Line));
            end if;
         end;
      end loop;
   end Print_Board;
end Solver;
