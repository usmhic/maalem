// One conversation of the customer.
import { conversationActions, loadConversation } from '#lib/server/views/conversation.ts';

export const load = loadConversation('');
export const actions = conversationActions;
