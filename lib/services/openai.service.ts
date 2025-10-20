import { generateText, ModelMessage } from "ai";
import { createOpenAI } from "@ai-sdk/openai";
import type { OpenAIProvider } from "@ai-sdk/openai";

/**
 * Servicio para interactuar con la API de OpenAI
 */
export class OpenAIService {
  private apiKey: string;
  private client: OpenAIProvider;

  constructor(apiKey: string) {
    if (!apiKey) {
      throw new Error("OpenAI API key es requerida");
    }
    this.apiKey = apiKey;
    this.client = createOpenAI({
      apiKey: this.apiKey,
    });
  }

  /**
   * Genera inspiración de diseño basada en una imagen y texto adicional
   */
  async generateDesignInspiration(
    imageBase64: string | undefined,
    projectTitle: string,
    additionalText?: string
  ): Promise<string> {
    const systemMessage = `Eres un experto en diseño web y en la generación de inspiración de diseño. Tu tarea es analizar la entrada del usuario (puede ser una imagen, texto, o ambos) y generar una inspiración de diseño detallada para un proyecto web titulado "${projectTitle}".
    INSTRUCCIONES:
    1. Si hay imagen, analiza colores, tipografías, estilos y elementos visuales de la imagen
    1b. Si hay solo texto, analiza cuidadosamente las indicaciones y el contexto descrito
    2. Genera una paleta de colores coherente con códigos hex específicos
    3. Define el estilo de tipografía apropiado (nombres de fuentes)
    4. Describe el mood y la estética general
    5. Sugiere elementos de diseño que se puedan aplicar a componentes web
    6. Mantén un tono profesional y técnico
    7. La inspiración debe ser específica y actionable para desarrollo web con Tailwind CSS v4
    8. Responde en español y sé muy específico con los detalles técnicos
    ${additionalText ? `9. IMPORTANTE: También considera el siguiente contexto adicional proporcionado por el usuario: "${additionalText}"` : ''}`;
    const userContent: Array<{ type: "image"; image: string } | { type: "text"; text: string }> = [];

    // Incluir imagen si está disponible
    if (imageBase64) {
      userContent.push({ type: "image", image: imageBase64 });
    }

    // Siempre incluye una instrucción de texto con el título del proyecto
    userContent.push({
      type: "text",
      text: `Genera inspiración de diseño para el proyecto "${projectTitle}"` + (imageBase64 ? " usando también la imagen adjunta." : "."),
    });

    // Agregar texto adicional si está presente
    if (additionalText) {
      userContent.push({
        type: "text",
        text: `Contexto adicional: ${additionalText}`,
      });
    }

    const messages: ModelMessage[] = [
      {
        role: "system",
        content: systemMessage,
      },
      {
        role: "user",
        content: userContent,
      },
    ];
    const model = this.client("gpt-4o-mini");
    const result = await generateText({
      model,
      messages,
    });
    return result.text;
  }
}
