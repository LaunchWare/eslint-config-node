export const publicFields = (user: { secret: string; name: string }) => {
  const { secret, ...rest } = user
  return rest
}
