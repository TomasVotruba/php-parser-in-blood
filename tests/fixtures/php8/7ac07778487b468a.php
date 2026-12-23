<?php enum Suit: string {
		case Hearts = 'H';
		const Wild = self::Hearts;
		public function color(): string { return 'red'; }
		public static function fromLabel(string $label): self {}
	}