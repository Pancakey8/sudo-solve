package Solver
  with SPARK_Mode
is
   type Cell is new Natural range 0 .. 9;
   subtype Board_Index is Positive range 1 .. 9;
   -- Row major
   type Board is array (Board_Index, Board_Index) of Cell;

   function Board_Initialized (B : Board) return Boolean
   is (for all I in B'Range (1) =>
         (for all J in B'Range (2) => B (I, J) in Cell'Range))
   with Ghost;

   function Board_All_Filled (B : Board) return Boolean
   is (for all I in B'Range (1) => (for all J in B'Range (2) => B (I, J) /= 0))
   with Ghost;

   function Is_Valid (B : Board) return Boolean
   with Pre => Board_Initialized (B);

   function Solve (B : in out Board) return Boolean
   with
     Side_Effects,
     Pre  => Board_Initialized (B),
     Post =>
       Board_Initialized (B)
       and then (if Solve'Result then Board_All_Filled (B));

   procedure Print_Board (B : Board);
end Solver;
