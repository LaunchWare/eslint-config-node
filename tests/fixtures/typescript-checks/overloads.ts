export function parse(value: string): string
export function parse(value: number): number
export function parse(value: string | number): string | number {
  return value
}

export class Reader {
  read(value: string): string
  read(value: number): number
  read(value: string | number): string | number {
    return value
  }
}

export type Shape = { kind: string }
export const Shape = { kind: "square" }
