import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { Research } from './ResearchPage';
import './styles.css';
import './research.css';

const root = document.getElementById('root');
if (!root) throw new Error('Missing application root');
createRoot(root).render(<StrictMode><Research /></StrictMode>);
