with Ada.Text_IO;         use Ada.Text_IO;
with GNAT.Semaphores;     use GNAT.Semaphores;

procedure Dinner_Philosophers_Waiter is
   task type Philosopher is
      entry Start (Id : Integer);
   end Philosopher;

   Forks : array (1 .. 5) of Counting_Semaphore (1, Default_Ceiling);
   Waiters : Counting_Semaphore (2, Default_Ceiling); --  philosophers to try eating

   task body Philosopher is
      Id : Integer;
      Left_Fork  : Integer;
      Right_Fork : Integer;
   begin
      accept Start (Id : in Integer) do
         Philosopher.Id := Id;
      end Start;

      Left_Fork  := Id;
      Right_Fork := Id rem 5 + 1;

      for I in 1 .. 10 loop
         Put_Line ("Philosopher" & Id'Img & " thinking, iteration" & I'Img);

         Waiters.Seize;
         Put_Line ("Philosopher" & Id'Img & " got waiter permission");

         Forks (Left_Fork).Seize;
         Put_Line ("Philosopher" & Id'Img & " took left fork" & Left_Fork'Img);

         Forks (Right_Fork).Seize;
         Put_Line ("Philosopher" & Id'Img & " took right fork" & Right_Fork'Img);

         Put_Line ("Philosopher" & Id'Img & " eating, iteration" & I'Img);

         Forks (Right_Fork).Release;
         Forks (Left_Fork).Release;
         Waiters.Release;

         Put_Line ("Philosopher" & Id'Img & " finished eating and released resources");
      end loop;
   end Philosopher;

   Philosophers : array (1 .. 5) of Philosopher;
begin
   for I in Philosophers'Range loop
      Philosophers (I).Start (I);
   end loop;
end Dinner_Philosophers_Waiter;