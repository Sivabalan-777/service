<?php
declare(strict_types=1);

namespace Core;

final class Validator
{
    public static function required(array $data, array $fields): array
    {
        $errors = [];

        foreach ($fields as $field) {
            $value = $data[$field] ?? null;
            if ($value === null || $value === '') {
                $errors[$field][] = 'This field is required.';
            }
        }

        return $errors;
    }
}
