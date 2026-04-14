import React from 'react';
import { useTranslation } from 'react-i18next';
import { Spinner } from '@fluentui/react-components';

interface LoadingSpinnerProps {
  label?: string;
}

export const LoadingSpinner: React.FC<LoadingSpinnerProps> = ({ 
  label 
}) => {
  const { t } = useTranslation();
  return (
    <div className="loading-container">
      <Spinner size="large" label={label ?? t('loadingDefault')} />
    </div>
  );
};
