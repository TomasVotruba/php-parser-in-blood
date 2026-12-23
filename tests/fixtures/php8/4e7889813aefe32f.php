<?php
class A
{
    #[Deprecated]
    public const B = 1;

    #[Column(type: 'string'), Index]
    private string $name;

    #[\Attributes\RunInSeparateProcess]
    public function test(): void
    {
    }
}
