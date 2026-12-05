import React from 'react';
import { createRoot } from 'react-dom/client';
import {
  Anchor,
  Button,
  MantineProvider,
  Paper,
  PasswordInput,
  Select,
  Stack,
  Text,
  TextInput,
  Textarea,
  Title,
} from '@mantine/core';
import '@mantine/core/styles.css';
import './ui.css';

const theme = {
  primaryColor: 'teal',
  defaultRadius: 'sm',
  fontFamily: 'Manrope, sans-serif',
  headings: { fontFamily: 'Manrope, sans-serif' },
};

function readData(element, key, fallback) {
  try {
    return JSON.parse(element.dataset[key] || '');
  } catch {
    return fallback;
  }
}

function Alerts({ items }) {
  if (!items.length) return null;
  return (
    <Stack gap="xs" mb="md">
      {items.map((item, index) => (
        <div className={`auth-alert auth-alert--${item[0]}`} role="alert" key={`${item[1]}-${index}`}>
          {item[1]}
        </div>
      ))}
    </Stack>
  );
}

function AuthLayout({ children, eyebrow, title, description, alerts, visualTitle, visualText }) {
  return (
    <main className="auth-layout">
      <section className="auth-visual" aria-label="Klinik Gigi">
        <div className="auth-visual__top"><span className="clinic-mark">KG</span><span>Klinik Gigi</span></div>
        <div className="auth-visual__copy">
          <span className="auth-eyebrow">{eyebrow}</span>
          <Title order={1}>{visualTitle}</Title>
          <Text>{visualText}</Text>
        </div>
        <div className="auth-visual__bottom">Perawatan gigi, dimulai dari percakapan yang baik.</div>
      </section>
      <section className="auth-panel">
        <div className="auth-card-wrap">
          <Alerts items={alerts} />
          <Title order={2}>{title}</Title>
          <Text c="dimmed" size="sm" mt={6} mb="xl">{description}</Text>
          {children}
        </div>
      </section>
    </main>
  );
}

function Login({ element }) {
  const alerts = readData(element, 'alerts', []);
  return (
    <AuthLayout
      eyebrow="KLINIK GIGI · PORTAL"
      title="Selamat datang kembali"
      description="Masuk untuk melanjutkan ke akun Anda."
      visualTitle="Senyum sehat dimulai di sini."
      visualText="Atur jadwal perawatan dan tetap terhubung dengan tim klinik Anda."
      alerts={alerts}
    >
      <Paper className="auth-paper" withBorder p="xl" radius="md">
        <form method="post" action={element.dataset.action}>
          <Stack gap="md">
            <TextInput name="username" label="Username" placeholder="Masukkan username" autoComplete="username" required autoFocus />
            <PasswordInput name="password" label="Password" placeholder="Masukkan password" autoComplete="current-password" required />
            <Button type="submit" size="md" fullWidth mt="xs">Masuk ke akun</Button>
          </Stack>
        </form>
        <Text size="sm" ta="center" mt="lg" c="dimmed">
          Belum punya akun? <Anchor href={element.dataset.registerUrl} fw={600}>Daftar sebagai pasien</Anchor>
        </Text>
      </Paper>
      <Text size="xs" c="dimmed" ta="center" mt="xl">Akses aman untuk pasien dan tim klinik.</Text>
    </AuthLayout>
  );
}

function Register({ element }) {
  const alerts = readData(element, 'alerts', []);
  return (
    <AuthLayout
      eyebrow="AKUN PASIEN"
      title="Buat akun pasien"
      description="Daftar untuk mengajukan jadwal dan memantau konfirmasi klinik."
      visualTitle="Mulai dengan satu langkah kecil."
      visualText="Sampaikan kebutuhan Anda, lalu tim klinik akan membantu menentukan jadwal."
      alerts={alerts}
    >
      <Paper className="auth-paper" withBorder p="xl" radius="md">
        <form method="post" action={element.dataset.action}>
          <Stack gap="md">
            <TextInput name="username" label="Username" placeholder="Buat username" autoComplete="username" maxLength={50} required />
            <PasswordInput name="password" label="Password" placeholder="Minimal 8 karakter" autoComplete="new-password" minLength={8} required />
            <PasswordInput name="password_confirmation" label="Ulangi password" placeholder="Masukkan lagi password" autoComplete="new-password" minLength={8} required />
            <Button type="submit" size="md" fullWidth mt="xs">Buat akun pasien</Button>
          </Stack>
        </form>
        <Text size="sm" ta="center" mt="lg" c="dimmed">
          Sudah terdaftar? <Anchor href={element.dataset.loginUrl} fw={600}>Masuk</Anchor>
        </Text>
      </Paper>
    </AuthLayout>
  );
}

function AppointmentRequest({ element }) {
  const doctors = readData(element, 'doctors', []);
  const services = readData(element, 'services', []);
  return (
    <div className="appointment-form">
      <Alerts items={readData(element, 'alerts', [])} />
      <form method="post" action={element.dataset.action}>
        <Stack gap="md">
        <TextInput name="topik" label="Topik konsultasi" placeholder="Contoh: pemeriksaan gigi" maxLength={150} required />
        <Select name="id_dokter" label="Dokter pilihan" placeholder="Pilih dokter" data={doctors} searchable required />
        <Select name="id_layanan" label="Layanan" placeholder="Pilih layanan" data={services} required />
        <div className="appointment-form__date-row">
          <TextInput name="tanggal_diminta" label="Tanggal yang diinginkan" type="date" min={element.dataset.today} required />
          <TextInput name="jam_diminta" label="Jam" type="time" required />
        </div>
        <Textarea name="keluhan" label="Keluhan atau pesan untuk klinik" placeholder="Ceritakan singkat kebutuhan Anda" minRows={4} autosize required />
          <Button type="submit" size="md">Kirim permintaan jadwal</Button>
        </Stack>
      </form>
    </div>
  );
}

function mount(selector, Component) {
  const element = document.querySelector(selector);
  if (element) createRoot(element).render(<MantineProvider theme={theme}><Component element={element} /></MantineProvider>);
}

mount('#mantine-login-root', Login);
mount('#mantine-register-root', Register);
mount('#mantine-appointment-root', AppointmentRequest);