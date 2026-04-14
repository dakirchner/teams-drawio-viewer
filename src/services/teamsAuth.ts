import * as microsoftTeams from '@microsoft/teams-js';

/**
 * Teams Context Interface
 */
export interface TeamsContext {
  teamId?: string;
  channelId?: string;
  teamName?: string;
  channelName?: string;
  userPrincipalName?: string;
  tenantId?: string;
}

/**
 * Initializes Teams SDK and returns the context.
 */
export const initializeTeams = async (): Promise<TeamsContext> => {
  try {
    await microsoftTeams.app.initialize();
    const context = await microsoftTeams.app.getContext();
    
    return {
      teamId: context.team?.groupId,
      channelId: context.channel?.id,
      teamName: context.team?.displayName,
      channelName: context.channel?.displayName,
      userPrincipalName: context.user?.userPrincipalName,
      tenantId: context.user?.tenant?.id
    };
  } catch (error) {
    console.error('Teams initialization failed:', error);
    throw new Error('Konnte Teams SDK nicht initialisieren. Bitte öffnen Sie die App in Microsoft Teams.');
  }
};

/**
 * Checks whether the app is running in Teams.
 */
export const isInTeams = (): boolean => {
  try {
    // Check if Teams SDK is available
    return typeof microsoftTeams !== 'undefined';
  } catch {
    return false;
  }
};

/**
 * Gets an SSO token for Graph API.
 * IMPORTANT: For production, a backend service should perform the token exchange.
 */
export const getSSOToken = async (): Promise<string> => {
  try {
    const token = await microsoftTeams.authentication.getAuthToken({
      resources: ['https://graph.microsoft.com']
    });
    return token;
  } catch (error: any) {
    console.error('SSO token request failed:', error);
    
    if (error.errorCode === 'consent_required') {
      throw new Error('Benutzer-Zustimmung erforderlich. Bitte erteilen Sie der App die erforderlichen Berechtigungen.');
    } else if (error.errorCode === 'interaction_required') {
      throw new Error('Interaktion erforderlich. Bitte melden Sie sich erneut an.');
    }
    
    throw new Error('Authentifizierung fehlgeschlagen.');
  }
};

/**
 * Opens a link in Teams (for external links).
 */
export const openLink = async (url: string): Promise<void> => {
  try {
    await microsoftTeams.app.openLink(url);
  } catch (error) {
    console.error('Failed to open link:', error);
    // Fallback: regular window.open
    window.open(url, '_blank');
  }
};
