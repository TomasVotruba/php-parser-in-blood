<?php abstract class A {
		public int $count = 0 {
			#[Pure] final get { return 1; }
			set => $value * 2;
		}
	}