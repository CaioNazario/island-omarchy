import { describe, expect, it } from 'vitest';
import { defaultEnvironments, type Environment } from './environments.js';
import {
  dropIndex,
  moveToOtherSide,
  renameEnvironment,
  selectionLabel,
  setEnvironmentIcon,
  stepWidget,
  usedCount,
  editorPanelHeight,
} from './environmentEditor.js';

const env: Environment = {
  name: 'Trabalho',
  icon: 'briefcase',
  left: ['event', 'pomodoro', 'ai'],
  right: ['hw'],
};

describe('renomear e trocar ícone', () => {
  it('troca só o ambiente escolhido e corta o nome em 20 caracteres', () => {
    const envs = renameEnvironment(
      defaultEnvironments('pt-BR'),
      1,
      'Um nome comprido demais para caber',
    );
    expect(envs[1]?.name).toBe('Um nome comprido dem');
    expect(envs[0]?.name).toBe(defaultEnvironments('pt-BR')[0]?.name);
  });

  it('ícone fora de ENV_ICONS não muda nada', () => {
    expect(setEnvironmentIcon([env], 0, 'code')[0]?.icon).toBe('code');
    expect(setEnvironmentIcon([env], 0, 'banana')[0]?.icon).toBe('briefcase');
  });
});

describe('stepWidget', () => {
  it('anda uma posição para trás ou para frente na mesma pílula', () => {
    expect(stepWidget(env, 'pomodoro', -1).left).toEqual(['pomodoro', 'event', 'ai']);
    expect(stepWidget(env, 'pomodoro', 1).left).toEqual(['event', 'ai', 'pomodoro']);
  });

  it('no limite, nada muda', () => {
    expect(stepWidget(env, 'event', -1)).toEqual(env);
    expect(stepWidget(env, 'ai', 1)).toEqual(env);
  });
});

describe('moveToOtherSide', () => {
  it('passa para o fim da outra pílula', () => {
    expect(moveToOtherSide(env, 'event')).toMatchObject({
      left: ['pomodoro', 'ai'],
      right: ['hw', 'event'],
    });
    expect(moveToOtherSide(env, 'hw')).toMatchObject({
      left: ['event', 'pomodoro', 'ai', 'hw'],
      right: [],
    });
  });
});

describe('selectionLabel', () => {
  it('"Pílula esquerda · 2 de 3"', () => {
    expect(selectionLabel(env, 'pomodoro', 'pt-BR')).toBe('Pílula esquerda · 2 de 3');
    expect(selectionLabel(env, 'hw', 'pt-BR')).toBe('Pílula direita · 1 de 1');
    expect(selectionLabel(env, 'note', 'pt-BR')).toBe('');
    expect(selectionLabel(env, 'pomodoro', 'en')).toBe('Left pill · 2 of 3');
  });
});

describe('usedCount', () => {
  it('widgets nas duas pílulas', () => {
    expect(usedCount(env)).toBe(4);
  });
});

describe('dropIndex', () => {
  const boxes = [
    { x: 100, width: 60 },
    { x: 162, width: 40 },
  ];

  it('solto sobre um widget, entra na posição dele', () => {
    expect(dropIndex(boxes, 120)).toBe(0);
    expect(dropIndex(boxes, 170)).toBe(1);
  });

  it('no espaço livre (antes ou depois), vai para o fim', () => {
    expect(dropIndex(boxes, 20)).toBeNull();
    expect(dropIndex(boxes, 300)).toBeNull();
  });
});

describe('editorPanelHeight', () => {
  it('soma a moldura (anel, padding e cabeçalho com as abas) à altura da aba', () => {
    expect(editorPanelHeight(400, 1080)).toBe(478);
  });

  it('para antes do fim da tela; o que sobra da aba rola', () => {
    expect(editorPanelHeight(2000, 720)).toBe(672);
  });
});
