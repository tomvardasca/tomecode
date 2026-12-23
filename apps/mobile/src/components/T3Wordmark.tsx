import type { ColorValue } from "react-native";
import Svg, { Path } from "react-native-svg";
import { withUniwind } from "uniwind";

const ThemedPath = withUniwind(Path);

export function T3Wordmark(props: {
  readonly height: number;
  readonly color?: ColorValue;
  readonly colorClassName?: string;
}) {
  const aspectRatio = 32 / 26;
  return (
    <Svg
      accessibilityLabel="Tome"
      height={props.height}
      width={props.height * aspectRatio}
      viewBox="0 3 32 26"
    >
      <ThemedPath
        d="M2 5H31L28 11H20V27H13V11H2ZM23 21H29V27H23Z"
        color={props.color}
        colorClassName={props.colorClassName}
        fill="currentColor"
      />
    </Svg>
  );
}
