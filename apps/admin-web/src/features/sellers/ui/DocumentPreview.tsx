import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { Alert } from "@/shared/components/feedback/Alert";
import { LoadingSpinner } from "@/shared/components/feedback/LoadingSpinner";
import { Modal } from "@/shared/components/modals/Modal";
import { Button, buttonClass } from "@/shared/components/ui/Button";
import { sellersApi } from "../data/sellers.api";
import type { DocumentType } from "../domain/seller";
import { errorText } from "./labels";

/**
 * The private file, fetched with the admin's token and shown in the page
 * (never a public link). PDFs in the browser's viewer, images as they are.
 */
export function DocumentPreview(props: {
  sellerId: string;
  type: DocumentType;
  fileName: string;
  contentType: string;
  onClose: () => void;
}) {
  const { t } = useTranslation();
  const [url, setUrl] = useState<string | null>(null);
  const [error, setError] = useState<unknown>(null);

  useEffect(() => {
    let objectUrl: string | null = null;
    let live = true;
    sellersApi
      .documentFile(props.sellerId, props.type)
      .then((blob) => {
        objectUrl = URL.createObjectURL(blob);
        if (live) setUrl(objectUrl);
      })
      .catch((e: unknown) => live && setError(e));
    return () => {
      live = false;
      if (objectUrl) URL.revokeObjectURL(objectUrl);
    };
  }, [props.sellerId, props.type]);

  return (
    <Modal
      open
      wide
      title={t(`sellers.documents.${props.type}`)}
      subtitle={props.fileName}
      onClose={props.onClose}
      actions={
        <>
          {url && (
            <a
              className={buttonClass("outline", "sm")}
              href={url}
              download={props.fileName}
            >
              {t("sellers.download")}
            </a>
          )}
          <Button size="sm" onClick={props.onClose}>
            {t("common.close")}
          </Button>
        </>
      }
    >
      <div className="grid h-full place-items-center overflow-hidden rounded-lg bg-background">
        {error ? (
          <Alert tone="error">{errorText(t, error)}</Alert>
        ) : !url ? (
          <LoadingSpinner />
        ) : props.contentType.startsWith("image/") ? (
          <img
            src={url}
            alt={props.fileName}
            className="max-h-full max-w-full object-contain"
          />
        ) : (
          <iframe
            src={url}
            title={props.fileName}
            className="size-full border-0"
          />
        )}
      </div>
    </Modal>
  );
}
