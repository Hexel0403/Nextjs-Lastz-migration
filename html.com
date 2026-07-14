"use client";

import { useState, useRef, useMemo } from "react";
import { createClient } from "@supabase/supabase-js";

const supabase = createClient(
  "https://fbuacifrhjjkkashdaqv.supabase.co",
  "sb_publishable_qnm1-davwkFFSuu6CPt2DQ_twH8jLJ0"
);
const SUPABASE_BUCKET = "LastZProfile";

const FACTIONS = ["Blood Rose", "Wings of Dawn", "Guard of Order"];
const TIERS = ["Regular", "Medium", "Advance", "Elite"];
const DESTROYERS = ["Hercules", "Destroyer", "Destroyer-EX"];

const dict = {
  en: {
    eyebrow: "SURVIVOR INTAKE",
    lead: "Fill out the dossier below. Accuracy affects your placement.",
    heroTitle: "SECTOR 999",
    heroSub: "SEASON 5 MIGRATION",
    tagline: "The wall needs warriors, not spectators. If you can hold a line, we want your file.",
    cta: "BEGIN INTAKE",
    status: "CHANNEL OPEN",
    fileHeader: "FILE // RECRUITMENT-999",
    tier: "Migration Tier",
    name: "Name (IGN)", namePh: "In-game name",
    alliance: "Alliance Name", alliancePh: "e.g. ABC",
    state: "Current State", statePh: "e.g. 452",
    profile: "Profile Screenshot (Power Details)",
    uploadT1: "Tap to attach image",
    uploadT2: "JPG / PNG — in-game profile showing your power",
    f1: "Formation 1 Arena Power", f2: "Formation 2 Arena Power", f3: "Formation 3 Arena Power",
    power: "Power", faction: "Faction", selectFaction: "Select faction",
    tank: "Tank Level", tankHint: "Current tank level.",
    t10: "T10 Research Progress", t10Hint: "Tier 10 (T10) research completion percentage.",
    comfortable: "Are you comfortable joining any alliance?",
    yes: "Yes", no: "No",
    notes: "Notes (Optional)", notesPh: "Anything else we should know",
    required: "* All fields required unless marked optional",
    submit: "SUBMIT DOSSIER",
    submitting: "TRANSMITTING...",
    received: "DOSSIER RECEIVED",
    receivedBody: "Thank you for applying. We'll reach out before the Sector 999 migration deadline.",
    close: "Close",
    errors: {
      tier: "Select a Migration Tier.", name: "Enter your Name (IGN).",
      alliance: "Enter your Alliance Name.", state: "Enter a valid Current State.",
      profile: "Upload your profile screenshot.",
      f1: "Enter Formation 1 Arena Power.", f1type: "Select a Formation 1 Faction.",
      f2: "Enter Formation 2 Arena Power.", f2type: "Select a Formation 2 Faction.",
      f3: "Enter Formation 3 Arena Power.", f3type: "Select a Formation 3 Faction.",
      destroyer: "Select a Destroyer.",
      comfortable: "Answer whether you're comfortable joining any alliance.",
      submitFailed: "Submission failed. Try again.",
    },
  },
  es: {
    eyebrow: "REGISTRO DE SUPERVIVIENTE",
    lead: "Completa el expediente con precisión.",
    heroTitle: "SECTOR 999", heroSub: "MIGRACIÓN TEMPORADA 5",
    tagline: "El muro necesita guerreros, no espectadores.",
    cta: "INICIAR REGISTRO", status: "CANAL ABIERTO",
    fileHeader: "ARCHIVO // RECLUTAMIENTO-999",
    tier: "Nivel de Migración",
    name: "Nombre (IGN)", namePh: "Nombre en el juego",
    alliance: "Nombre de la Alianza", alliancePh: "ej. ABC",
    state: "Estado Actual", statePh: "ej. 452",
    profile: "Captura de Perfil (Poder)",
    uploadT1: "Toca para adjuntar imagen",
    uploadT2: "JPG / PNG — captura del perfil mostrando tu poder",
    f1: "Poder Arena Formación 1", f2: "Poder Arena Formación 2", f3: "Poder Arena Formación 3",
    power: "Poder", faction: "Facción", selectFaction: "Selecciona facción",
    tank: "Nivel de Tanque", tankHint: "Nivel de tanque actual.",
    t10: "Progreso Investigación T10", t10Hint: "Porcentaje de investigación T10 completado.",
    comfortable: "¿Te sientes cómodo uniéndote a cualquier alianza?",
    yes: "Sí", no: "No",
    notes: "Notas (Opcional)", notesPh: "Algo más que debamos saber",
    required: "* Todos los campos son obligatorios salvo indicación",
    submit: "ENVIAR EXPEDIENTE", submitting: "TRANSMITIENDO...",
    received: "EXPEDIENTE RECIBIDO",
    receivedBody: "Gracias por aplicar. Te contactaremos antes de la fecha límite.",
    close: "Cerrar",
    errors: {
      tier: "Selecciona un Nivel de Migración.", name: "Ingresa tu Nombre (IGN).",
      alliance: "Ingresa el Nombre de tu Alianza.", state: "Ingresa un Estado válido.",
      profile: "Sube tu captura de perfil.",
      f1: "Ingresa el Poder de Formación 1.", f1type: "Selecciona la Facción 1.",
      f2: "Ingresa el Poder de Formación 2.", f2type: "Selecciona la Facción 2.",
      f3: "Ingresa el Poder de Formación 3.", f3type: "Selecciona la Facción 3.",
      destroyer: "Selecciona un Destructor.",
      comfortable: "Responde si te sientes cómodo uniéndote a cualquier alianza.",
      submitFailed: "Error al enviar. Intenta de nuevo.",
    },
  },
  ko: {
    eyebrow: "생존자 등록", lead: "아래 서류를 정확히 작성해 주세요.",
    heroTitle: "SECTOR 999", heroSub: "시즌 5 이주",
    tagline: "벽은 구경꾼이 아니라 전사를 필요로 합니다.",
    cta: "등록 시작", status: "접수 중",
    fileHeader: "파일 // 모집-999",
    tier: "이주 등급",
    name: "이름 (게임 닉네임)", namePh: "게임 내 닉네임",
    alliance: "연맹 이름", alliancePh: "예: ABC",
    state: "현재 스테이트", statePh: "예: 452",
    profile: "프로필 스크린샷 (전투력)",
    uploadT1: "탭하여 이미지 첨부",
    uploadT2: "JPG / PNG — 전투력이 보이는 프로필 스크린샷",
    f1: "진형 1 투기장 전투력", f2: "진형 2 투기장 전투력", f3: "진형 3 투기장 전투력",
    power: "전투력", faction: "진영", selectFaction: "진영 선택",
    tank: "전차 레벨", tankHint: "현재 전차 레벨.",
    t10: "T10 연구 진행도", t10Hint: "T10 연구 완료 비율.",
    comfortable: "어떤 연맹이든 가입할 의향이 있으신가요?",
    yes: "예", no: "아니오",
    notes: "메모 (선택)", notesPh: "알려주고 싶은 내용",
    required: "* 선택 사항 외 모든 항목은 필수입니다",
    submit: "서류 제출", submitting: "전송 중...",
    received: "서류 접수 완료",
    receivedBody: "감사합니다. 마감 전에 연락드리겠습니다.",
    close: "닫기",
    errors: {
      tier: "이주 등급을 선택해 주세요.", name: "이름을 입력해 주세요.",
      alliance: "연맹 이름을 입력해 주세요.", state: "유효한 스테이트를 입력해 주세요.",
      profile: "프로필 스크린샷을 업로드해 주세요.",
      f1: "진형 1 전투력을 입력해 주세요.", f1type: "진형 1 진영을 선택해 주세요.",
      f2: "진형 2 전투력을 입력해 주세요.", f2type: "진형 2 진영을 선택해 주세요.",
      f3: "진형 3 전투력을 입력해 주세요.", f3type: "진형 3 진영을 선택해 주세요.",
      destroyer: "구축함을 선택해 주세요.",
      comfortable: "가입 의향을 답변해 주세요.",
      submitFailed: "제출 실패. 다시 시도해 주세요.",
    },
  },
  zh: {
    eyebrow: "幸存者登记", lead: "请准确填写以下档案。",
    heroTitle: "SECTOR 999", heroSub: "第五赛季迁移",
    tagline: "高墙需要战士，不是旁观者。",
    cta: "开始登记", status: "开放申请",
    fileHeader: "档案 // 招募-999",
    tier: "迁移等级",
    name: "名称（游戏昵称）", namePh: "游戏内昵称",
    alliance: "联盟名称", alliancePh: "例如 ABC",
    state: "当前州", statePh: "例如 452",
    profile: "个人资料截图（战力）",
    uploadT1: "点击附加图片",
    uploadT2: "JPG / PNG — 显示战力的个人资料截图",
    f1: "阵型1竞技场战力", f2: "阵型2竞技场战力", f3: "阵型3竞技场战力",
    power: "战力", faction: "阵营", selectFaction: "选择阵营",
    tank: "坦克等级", tankHint: "当前坦克等级。",
    t10: "T10研究进度", t10Hint: "T10研究完成百分比。",
    comfortable: "您是否愿意加入任何联盟？",
    yes: "是", no: "否",
    notes: "备注（选填）", notesPh: "还有其他想让我们知道的",
    required: "* 除选填外所有字段均为必填",
    submit: "提交档案", submitting: "传输中...",
    received: "档案已接收",
    receivedBody: "感谢申请，我们将在截止日期前与您联系。",
    close: "关闭",
    errors: {
      tier: "请选择迁移等级。", name: "请输入名称。",
      alliance: "请输入联盟名称。", state: "请输入有效的州。",
      profile: "请上传个人资料截图。",
      f1: "请输入阵型1战力。", f1type: "请选择阵型1阵营。",
      f2: "请输入阵型2战力。", f2type: "请选择阵型2阵营。",
      f3: "请输入阵型3战力。", f3type: "请选择阵型3阵营。",
      destroyer: "请选择驱逐舰类型。",
      comfortable: "请回答是否愿意加入任何联盟。",
      submitFailed: "提交失败，请重试。",
    },
  },
} as const;

type Lang = keyof typeof dict;
type FKey = "f1" | "f2" | "f3";
type FTypeKey = "f1type" | "f2type" | "f3type";

export default function Page() {
  const [lang, setLang] = useState<Lang>("en");
  const t = dict[lang];
  const fileRef = useRef<HTMLInputElement>(null);

  const [form, setForm] = useState({
    tier: "", name: "", alliance: "", state: "",
    f1: "", f1type: "", f2: "", f2type: "", f3: "", f3type: "",
    tank: 1, destroyer: "", t10: 0, comfortable: "", notes: "",
  });
  const [file, setFile] = useState<File | null>(null);
  const [preview, setPreview] = useState<string>("");
  const [errors, setErrors] = useState<string[]>([]);
  const [submitting, setSubmitting] = useState(false);
  const [done, setDone] = useState(false);

  function update<K extends keyof typeof form>(key: K, val: (typeof form)[K]) {
    setForm((f) => ({ ...f, [key]: val }));
  }

  function onFile(f: File | null) {
    setFile(f);
    if (!f) { setPreview(""); return; }
    const reader = new FileReader();
    reader.onload = (e) => setPreview(e.target?.result as string);
    reader.readAsDataURL(f);
  }

  const errList = useMemo(() => {
    const e: string[] = [];
    const er = t.errors;
    if (!form.tier) e.push(er.tier);
    if (!form.name.trim()) e.push(er.name);
    if (!form.alliance.trim()) e.push(er.alliance);
    if (!form.state || Number(form.state) <= 0) e.push(er.state);
    if (!file) e.push(er.profile);
    if (form.f1 === "") e.push(er.f1);
    if (!form.f1type) e.push(er.f1type);
    if (form.f2 === "") e.push(er.f2);
    if (!form.f2type) e.push(er.f2type);
    if (form.f3 === "") e.push(er.f3);
    if (!form.f3type) e.push(er.f3type);
    if (!form.destroyer) e.push(er.destroyer);
    if (!form.comfortable) e.push(er.comfortable);
    return e;
  }, [form, file, t]);

  async function onSubmit(ev: React.FormEvent) {
    ev.preventDefault();
    if (errList.length) { setErrors(errList); return; }
    setErrors([]);
    setSubmitting(true);
    try {
      const ext = file!.name.split(".").pop();
      const fileName = `${Date.now()}_${Math.random().toString(36).slice(2)}.${ext}`;
      const { error: upErr } = await supabase.storage.from(SUPABASE_BUCKET).upload(fileName, file!);
      if (upErr) throw upErr;
      const { data: urlData } = supabase.storage.from(SUPABASE_BUCKET).getPublicUrl(fileName);

      const { error: insErr } = await supabase.from("applications").insert({
        migration_tier: form.tier,
        name: form.name,
        alliance: form.alliance,
        state: Number(form.state),
        profile_image_url: urlData.publicUrl,
        f1_power: Number(form.f1),
        f1_faction: form.f1type,
        f2_power: Number(form.f2),
        f2_faction: form.f2type,
        f3_power: Number(form.f3),
        f3_faction: form.f3type,
        tank_level: form.tank,
        destroyer: form.destroyer,
        t10_progress: form.t10,
        comfortable: form.comfortable,
        notes: form.notes,
      });
      if (insErr) throw insErr;
      setDone(true);
    } catch (err: any) {
      setErrors([t.errors.submitFailed + (err?.message ? ` (${err.message})` : "")]);
    } finally {
      setSubmitting(false);
    }
  }

  function resetAll() {
    setForm({ tier: "", name: "", alliance: "", state: "", f1: "", f1type: "", f2: "", f2type: "", f3: "", f3type: "", tank: 1, destroyer: "", t10: 0, comfortable: "", notes: "" });
    setFile(null); setPreview(""); setDone(false); setErrors([]);
    if (fileRef.current) fileRef.current.value = "";
  }

  return (
    <div className="page">
      <div className="hazardBar" />
      <nav className="nav">
        <div className="wrap navRow">
          <div className="brand"><span className="sirenDot" />SECTOR·999</div>
          <select value={lang} onChange={(e) => setLang(e.target.value as Lang)} className="langSelect">
            <option value="en">English</option>
            <option value="es">Español</option>
            <option value="ko">한국어</option>
            <option value="zh">Mandarin</option>
          </select>
        </div>
      </nav>

      <header className="hero">
        <h1 className="heroTitle">
          {t.heroTitle}
          <span className="heroSub">{t.heroSub}</span>
        </h1>
        <p className="tagline">{t.tagline}</p>
        <a href="#intake" className="btn btnPrimary">{t.cta}</a>
      </header>

      <section id="intake" className="wrap section">
        <span className="eyebrow">{t.eyebrow}</span>
        <p className="lead">{t.lead}</p>

        <div className="dossier scanlines">
          <div className="dossierHead">
            <span>{t.fileHeader}</span>
            <span className="statusOk"><span className="okDot" />{t.status}</span>
          </div>

          <form onSubmit={onSubmit} className="form">
            {errors.length > 0 && (
              <ul className="errorList">
                {errors.map((e, i) => <li key={i}>{e}</li>)}
              </ul>
            )}

            <div className="field">
              <label className="label">{t.tier}</label>
              <div className="pillGrid pillGrid4">
                {TIERS.map((tier) => (
                  <button type="button" key={tier} onClick={() => update("tier", tier)}
                    className={`pill ${form.tier === tier ? "pillActiveAmber" : ""}`}>
                    {tier}
                  </button>
                ))}
              </div>
            </div>

            <div className="row2">
              <div className="field">
                <label className="label">{t.name}</label>
                <input className="input" value={form.name} onChange={(e) => update("name", e.target.value)} placeholder={t.namePh} />
              </div>
              <div className="field">
                <label className="label">{t.alliance}</label>
                <input className="input" value={form.alliance} onChange={(e) => update("alliance", e.target.value)} placeholder={t.alliancePh} />
              </div>
            </div>

            <div className="field">
              <label className="label">{t.state}</label>
              <input className="input" type="number" min={1} value={form.state} onChange={(e) => update("state", e.target.value)} placeholder={t.statePh} />
            </div>

            <div className="field">
              <label className="label">{t.profile}</label>
              <label className="uploadBox">
                <div className="avatar">
                  {preview ? <img src={preview} alt="preview" /> : "No image"}
                </div>
                <div>
                  <div className="uploadT1">{file ? file.name : t.uploadT1}</div>
                  <div className="uploadT2">{t.uploadT2}</div>
                </div>
                <input ref={fileRef} type="file" accept="image/*" className="hiddenInput"
                  onChange={(e) => onFile(e.target.files?.[0] ?? null)} />
              </label>
            </div>

            {(["f1", "f2", "f3"] as FKey[]).map((key, idx) => (
              <div key={key} className="formationBlock">
                <span className="formationTitle">
                  {idx === 0 ? t.f1 : idx === 1 ? t.f2 : t.f3}
                </span>
                <div className="row2">
                  <input className="input" type="number" min={0} placeholder={t.power}
                    value={form[key]} onChange={(e) => update(key, e.target.value)} />
                  <select className="input select"
                    value={form[`${key}type` as FTypeKey]}
                    onChange={(e) => update(`${key}type` as FTypeKey, e.target.value)}>
                    <option value="">{t.selectFaction}</option>
                    {FACTIONS.map((f) => <option key={f} value={f}>{f}</option>)}
                  </select>
                </div>
              </div>
            ))}

            <div className="field">
              <label className="label">{t.tank}</label>
              <div className="sliderTrack">
                <input type="range" min={1} max={350} value={form.tank}
                  onChange={(e) => update("tank", Number(e.target.value))} />
                <span className="sliderVal">{form.tank}</span>
              </div>
              <span className="hint">{t.tankHint}</span>
            </div>

            <div className="pillGrid pillGrid3">
              {DESTROYERS.map((d) => (
                <button type="button" key={d} onClick={() => update("destroyer", d)}
                  className={`pill ${form.destroyer === d ? "pillActiveAmber" : ""}`}>
                  {d}
                </button>
              ))}
            </div>

            <div className="field">
              <label className="label">{t.t10}</label>
              <div className="sliderTrack">
                <input type="range" min={0} max={100} value={form.t10}
                  onChange={(e) => update("t10", Number(e.target.value))} />
                <span className="sliderVal">{form.t10}%</span>
              </div>
              <span className="hint">{t.t10Hint}</span>
            </div>

            <div className="field">
              <label className="label">{t.comfortable}</label>
              <div className="pillGrid pillGrid2">
                {(["Yes", "No"] as const).map((v) => (
                  <button type="button" key={v} onClick={() => update("comfortable", v)}
                    className={`pill ${form.comfortable === v ? "pillActiveToxic" : ""}`}>
                    {v === "Yes" ? t.yes : t.no}
                  </button>
                ))}
              </div>
            </div>

            <div className="field">
              <label className="label">{t.notes}</label>
              <textarea className="input textarea" value={form.notes} onChange={(e) => update("notes", e.target.value)} placeholder={t.notesPh} />
            </div>

            <div className="submitRow">
              <span className="hint mono">{t.required}</span>
              <button type="submit" disabled={submitting} className="btn btnPrimary">
                {submitting ? t.submitting : t.submit}
              </button>
            </div>
          </form>
        </div>
      </section>

      <footer className="footer">
        <div className="wrap footerRow">
          <span>SECTOR 999 · SEASON 5</span>
          <span className="mono">STATUS: RECRUITING</span>
        </div>
      </footer>

      {done && (
        <div className="overlay">
          <div className="successCard">
            <div className="stamp">{t.received}</div>
            <p className="hint">{t.receivedBody}</p>
            <button onClick={resetAll} className="btn btnGhost">{t.close}</button>
          </div>
        </div>
      )}

      <style jsx global>{`
        @import url("https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;700&display=swap");
        :root {
          --void: #0c0d0a; --concrete: #17180f; --panel2: #1e2015;
          --rust: #c1432a; --rustbright: #e2572f; --amber: #e8a33d;
          --toxic: #9caa3d; --bone: #ece7d8; --muted: #8f9179;
          --line: rgba(236,231,216,.16);
        }
        * { box-sizing: border-box; }
        body { margin: 0; background: var(--void); color: var(--bone); font-family: "Barlow Condensed", sans-serif; }
        ::selection { background: var(--rust); color: var(--bone); }
        input[type=range] {
          -webkit-appearance: none; appearance: none; height: 8px; border-radius: 2px;
          background: var(--void); border: 1px solid var(--line); cursor: pointer; flex: 1;
        }
        input[type=range]::-webkit-slider-thumb {
          -webkit-appearance: none; width: 22px; height: 22px; background: var(--amber);
          border: 3px solid var(--rust); border-radius: 2px; margin-top: -8px; cursor: pointer;
        }
        input[type=range]::-moz-range-thumb {
          width: 22px; height: 22px; background: var(--amber); border: 3px solid var(--rust);
          border-radius: 2px; cursor: pointer;
        }
      `}</style>

      <style jsx>{`
        .page { min-height: 100vh; }
        .wrap { max-width: 760px; margin: 0 auto; padding: 0 20px; }
        .hazardBar {
          height: 10px;
          background: repeating-linear-gradient(135deg, var(--amber) 0 18px, var(--void) 18px 36px);
        }
        .nav {
          position: sticky; top: 0; z-index: 40; background: rgba(12,13,10,.9);
          backdrop-filter: blur(6px); border-bottom: 1px solid var(--line);
        }
        .navRow { display: flex; align-items: center; justify-content: space-between; height: 56px; }
        .brand {
          font-family: "Anton", sans-serif; font-size: 1.1rem; letter-spacing: .04em;
          display: flex; align-items: center; gap: 8px;
        }
        .sirenDot {
          width: 8px; height: 8px; border-radius: 50%; background: var(--rust);
          animation: siren 1.6s ease-in-out infinite;
        }
        @keyframes siren {
          0%, 100% { opacity: 1; box-shadow: 0 0 6px 2px rgba(193,67,42,.7); }
          50% { opacity: .35; box-shadow: 0 0 2px 0 rgba(193,67,42,.3); }
        }
        .langSelect {
          background: var(--void); border: 1px solid var(--rust); color: var(--amber);
          font-family: "JetBrains Mono", monospace; font-size: .72rem; padding: 5px 8px; border-radius: 3px;
        }
        .hero { max-width: 760px; margin: 0 auto; padding: 64px 20px 40px; text-align: center; }
        .heroTitle { font-family: "Anton", sans-serif; font-size: clamp(2.4rem, 8vw, 3.6rem); line-height: 1; margin: 0; }
        .heroSub { display: block; color: var(--rustbright); font-size: clamp(1.2rem, 5vw, 1.6rem); letter-spacing: .18em; margin-top: 8px; }
        .tagline { color: var(--muted); max-width: 440px; margin: 16px auto 0; }
        .btn {
          display: inline-block; font-weight: 600; text-transform: uppercase; letter-spacing: .05em;
          padding: 13px 28px; border-radius: 3px; border: 1px solid transparent; cursor: pointer;
          text-decoration: none; font-family: "Barlow Condensed", sans-serif; font-size: .95rem;
        }
        .btnPrimary { background: var(--rust); color: var(--bone); margin-top: 24px; }
        .btnPrimary:hover { background: var(--rustbright); }
        .btnPrimary:disabled { opacity: .5; cursor: not-allowed; }
        .btnGhost { border-color: var(--line); color: var(--bone); background: transparent; margin-top: 20px; }
        .btnGhost:hover { border-color: var(--rust); }
        .section { padding-bottom: 90px; }
        .eyebrow {
          display: block; font-family: "JetBrains Mono", monospace; color: var(--amber);
          font-size: .85rem; letter-spacing: .14em; text-transform: uppercase; margin-bottom: 6px;
        }
        .lead { color: var(--muted); margin-bottom: 28px; }
        .dossier { position: relative; background: var(--concrete); border: 1px solid var(--line); border-radius: 4px; overflow: hidden; }
        .scanlines::before {
          content: ""; position: absolute; inset: 0; pointer-events: none; mix-blend-mode: overlay;
          background: repeating-linear-gradient(to bottom, rgba(236,231,216,.03) 0px, rgba(236,231,216,.03) 1px, transparent 1px, transparent 3px);
        }
        .dossierHead {
          display: flex; justify-content: space-between; align-items: center; padding: 16px 22px;
          border-bottom: 1px dashed var(--line); font-family: "JetBrains Mono", monospace; font-size: .75rem; color: var(--muted);
        }
        .statusOk { color: var(--toxic); display: flex; align-items: center; gap: 6px; }
        .okDot { width: 6px; height: 6px; border-radius: 50%; background: var(--toxic); }
        .form { padding: 22px; display: flex; flex-direction: column; gap: 22px; position: relative; }
        .errorList { color: var(--rustbright); font-size: .85rem; margin: 0; padding-left: 18px; }
        .field { display: flex; flex-direction: column; gap: 8px; }
        .label { font-size: .78rem; text-transform: uppercase; letter-spacing: .06em; color: var(--amber); font-weight: 600; }
        .hint { font-size: .78rem; color: var(--muted); }
        .mono { font-family: "JetBrains Mono", monospace; }
        .input {
          background: var(--void); border: 1px solid var(--line); color: var(--bone);
          padding: 9px 12px; border-radius: 3px; font-family: "Barlow Condensed", sans-serif; font-size: .96rem; width: 100%;
        }
        .input:focus { border-color: var(--rust); outline: none; }
        .textarea { min-height: 78px; resize: vertical; }
        .row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        @media (max-width: 560px) { .row2 { grid-template-columns: 1fr; } }
        .uploadBox {
          display: flex; align-items: center; gap: 14px; border: 1px dashed var(--line); border-radius: 3px;
          padding: 14px; background: var(--void); cursor: pointer;
        }
        .uploadBox:hover { border-color: var(--rust); }
        .avatar {
          width: 60px; height: 60px; border-radius: 50%; background: var(--panel2); border: 1px solid var(--line);
          display: flex; align-items: center; justify-content: center; overflow: hidden; flex-shrink: 0;
          font-size: .65rem; color: var(--muted); text-align: center;
        }
        .avatar img { width: 100%; height: 100%; object-fit: cover; }
        .uploadT1 { font-size: .92rem; }
        .uploadT2 { font-size: .76rem; color: var(--muted); }
        .hiddenInput { display: none; }
        .formationBlock { background: var(--void); border: 1px solid var(--line); border-radius: 3px; padding: 14px; }
        .formationTitle {
          display: block; font-family: "JetBrains Mono", monospace; color: var(--amber);
          font-size: .78rem; text-transform: uppercase; letter-spacing: .06em; margin-bottom: 10px;
        }
        .sliderTrack { display: flex; align-items: center; gap: 14px; }
        .sliderVal { font-family: "JetBrains Mono", monospace; color: var(--amber); min-width: 46px; text-align: right; }
        .pillGrid { display: grid; gap: 8px; }
        .pillGrid2 { grid-template-columns: repeat(2, 1fr); }
        .pillGrid3 { grid-template-columns: repeat(3, 1fr); }
        .pillGrid4 { grid-template-columns: repeat(4, 1fr); }
        @media (max-width: 480px) { .pillGrid4 { grid-template-columns: repeat(2, 1fr); } }
        .pill {
          padding: 9px 4px; font-size: .74rem; font-family: "JetBrains Mono", monospace; text-transform: uppercase;
          border: 1px solid var(--line); color: var(--muted); background: var(--void); border-radius: 3px; cursor: pointer;
        }
        .pill:hover { border-color: var(--rust); color: var(--bone); }
        .pillActiveAmber { background: var(--amber); color: var(--void); border-color: var(--amber); }
        .pillActiveToxic { background: var(--toxic); color: var(--void); border-color: var(--toxic); }
        .submitRow { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 14px; }
        .footer { border-top: 1px solid var(--line); padding: 30px 0; color: var(--muted); font-size: .85rem; }
        .footerRow { display: flex; justify-content: space-between; flex-wrap: wrap; gap: 8px; }
        .overlay { position: fixed; inset: 0; background: rgba(12,13,10,.95); z-index: 50; display: flex; align-items: center; justify-content: center; padding: 20px; }
        .successCard { background: var(--concrete); border: 1px solid var(--rust); max-width: 420px; width: 100%; padding: 34px 30px; border-radius: 4px; text-align: center; }
        .stamp {
          display: inline-block; border: 2px solid var(--rustbright); color: var(--rustbright);
          font-family: "Anton", sans-serif; font-size: 1.4rem; letter-spacing: .06em; padding: 8px 20px;
          transform: rotate(-6deg); margin-bottom: 18px;
        }
      `}</style>
    </div>
  );
}
