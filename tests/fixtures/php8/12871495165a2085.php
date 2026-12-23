<?php
enum RedirectUrlToken: string implements HasLabel
{
    case PageLink     = 'pagelink';
    case FormField    = 'formfield';

    public static function names(): array
    {
        return array_column(self::cases(), 'value');
    }
}
