import Image from 'next/image';

export function FoodFlowLogo({ size }: { size: number }) {
  return (
    <Image
      className="brand-logo-icon"
      src="/foodflow.png"
      alt=""
      width={size}
      height={size}
      unoptimized
    />
  );
}
