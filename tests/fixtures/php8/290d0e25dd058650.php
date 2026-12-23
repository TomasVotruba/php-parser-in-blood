<?php
	class Point {
		public function __construct (
			public int $x = 0 ,
			protected string $name = 'p' ,
			private float ...$rest
		) { }
	}