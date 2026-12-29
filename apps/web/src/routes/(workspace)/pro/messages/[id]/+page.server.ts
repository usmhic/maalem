// One conversation of the professional.
import { conversationActions, loadConversation } from '#lib/server/views/conversation.ts';

export const load = loadConversation('/pro');
export const actions = conversationActions;
