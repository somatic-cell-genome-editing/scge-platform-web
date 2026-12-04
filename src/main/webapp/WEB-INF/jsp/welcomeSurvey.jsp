<%--
  Welcome popup shown on a visitor's first visit, asking who they are (Researcher, Clinician,
  Patient/Caregiver or Other) because our funders ask who uses the SCGE Platform.
  The answer is sent to Google Analytics (googleAnalytics.jsp) as an event:
    welcome_researcher, welcome_clinician, welcome_patient_caregiver, welcome_other
    (with the optional text as the "other_text" parameter), or welcome_skipped.
  A cookie (scge_visitor_type, one year) keeps the popup from showing again.
--%>
<style>
  #scgeWelcome {
    position: fixed;
    inset: 0;
    z-index: 2000;
    display: none;
    align-items: center;
    justify-content: center;
    padding: 16px;
    background: rgba(11, 46, 89, 0.45);
    font-family: 'Roboto', Arial, sans-serif;
  }
  #scgeWelcome.open {
    display: flex;
  }
  #scgeWelcome .welcome-card {
    position: relative;
    width: 100%;
    max-width: 520px;
    background: #fff;
    border-radius: 16px;
    box-shadow: 0 20px 50px rgba(15, 35, 70, 0.25);
    padding: 28px 28px 20px;
    text-align: center;
  }
  #scgeWelcome .welcome-close {
    position: absolute;
    top: 10px;
    right: 14px;
    border: none;
    background: none;
    font-size: 1.5rem;
    line-height: 1;
    color: #6b7684;
    cursor: pointer;
  }
  #scgeWelcome h2 {
    font-size: 1.4rem;
    font-weight: 700;
    color: #0b2e59;
    margin: 6px 0 8px;
  }
  #scgeWelcome .welcome-intro {
    color: #4a5560;
    font-size: 0.95rem;
    margin: 0 0 20px;
  }
  #scgeWelcome .welcome-choices {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 10px;
  }
  #scgeWelcome .welcome-choice {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
    padding: 16px 10px;
    border: 1px solid #d6e0ef;
    border-radius: 12px;
    background: #f7f9fc;
    color: #0b2e59;
    font-size: 0.95rem;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.15s, border-color 0.15s, transform 0.15s;
  }
  #scgeWelcome .welcome-choice i {
    font-size: 1.5rem;
    color: #1a66d2;
  }
  /* :focus-visible so the first choice (focused for keyboard users) doesn't look pre-selected */
  #scgeWelcome .welcome-choice:hover,
  #scgeWelcome .welcome-choice:focus-visible {
    background: #eef3fb;
    border-color: #1a66d2;
    transform: translateY(-1px);
    outline: none;
  }
  #scgeWelcome .welcome-choice.selected {
    background: #eef3fb;
    border-color: #1a66d2;
  }
  #scgeWelcome .welcome-other {
    display: none;
    margin-top: 14px;
    gap: 8px;
  }
  #scgeWelcome .welcome-other.open {
    display: flex;
  }
  #scgeWelcome .welcome-other input {
    flex: 1;
    min-width: 0;
    border: 1px solid #ccd3dd;
    border-radius: 8px;
    padding: 8px 12px;
    font-size: 0.95rem;
  }
  #scgeWelcome .welcome-other button {
    border: none;
    border-radius: 8px;
    background: #1a66d2;
    color: #fff;
    padding: 8px 16px;
    font-weight: 500;
    cursor: pointer;
  }
  #scgeWelcome .welcome-skip {
    display: inline-block;
    margin-top: 16px;
    border: none;
    background: none;
    color: #6b7684;
    font-size: 0.85rem;
    text-decoration: underline;
    cursor: pointer;
  }
  #scgeWelcome .welcome-thanks {
    display: none;
    color: #0b2e59;
    font-size: 1rem;
    margin: 12px 0 4px;
  }
  @media (max-width: 420px) {
    #scgeWelcome .welcome-choices {
      grid-template-columns: 1fr;
    }
  }
</style>

<div id="scgeWelcome" role="dialog" aria-modal="true" aria-labelledby="scgeWelcomeTitle">
  <div class="welcome-card">
    <button type="button" class="welcome-close" aria-label="Close" data-welcome-skip>&times;</button>
    <h2 id="scgeWelcomeTitle">Welcome to the SCGE Platform</h2>
    <p class="welcome-intro">
      We're glad you're here. To help us improve the Platform and report to our funders,
      please tell us a little about yourself. Which best describes you?
    </p>
    <div class="welcome-question">
      <div class="welcome-choices">
        <button type="button" class="welcome-choice" data-welcome-answer="researcher">
          <i class="fa-solid fa-flask" aria-hidden="true"></i>Researcher
        </button>
        <button type="button" class="welcome-choice" data-welcome-answer="clinician">
          <i class="fa-solid fa-user-doctor" aria-hidden="true"></i>Clinician
        </button>
        <button type="button" class="welcome-choice" data-welcome-answer="patient_caregiver">
          <i class="fa-solid fa-hand-holding-heart" aria-hidden="true"></i>Patient / Caregiver
        </button>
        <button type="button" class="welcome-choice" data-welcome-answer="other">
          <i class="fa-solid fa-ellipsis" aria-hidden="true"></i>Other
        </button>
      </div>
      <div class="welcome-other">
        <input type="text" id="scgeWelcomeOtherText" maxlength="100"
               placeholder="Tell us more (optional)" aria-label="Describe yourself (optional)">
        <button type="button" data-welcome-submit-other>Submit</button>
      </div>
      <button type="button" class="welcome-skip" data-welcome-skip>Skip for now</button>
    </div>
    <p class="welcome-thanks" aria-live="polite">Thank you! Enjoy exploring the SCGE Platform.</p>
  </div>
</div>

<script>
  (function () {
    var COOKIE = 'scge_visitor_type';
    var popup = document.getElementById('scgeWelcome');
    if (!popup || document.cookie.split('; ').some(function (c) { return c.indexOf(COOKIE + '=') === 0; })) {
      return;
    }

    function remember(answer) {
      document.cookie = COOKIE + '=' + encodeURIComponent(answer)
          + '; max-age=' + (365 * 24 * 60 * 60) + '; path=/; SameSite=Lax'
          + (location.protocol === 'https:' ? '; Secure' : '');
    }

    function record(answer, otherText) {
      if (typeof gtag === 'function') {
        var params = {visitor_type: answer};
        if (otherText) {
          params.other_text = otherText.substring(0, 100);
        }
        gtag('event', 'welcome_' + answer, params);
      }
    }

    function close() {
      popup.classList.remove('open');
      document.removeEventListener('keydown', onKey);
    }

    function finish(answer, otherText) {
      remember(answer);
      record(answer, otherText);
      if (answer === 'skipped') {
        close();
        return;
      }
      popup.querySelector('.welcome-question').style.display = 'none';
      popup.querySelector('.welcome-thanks').style.display = 'block';
      setTimeout(close, 1500);
    }

    function onKey(e) {
      if (e.key === 'Escape') {
        finish('skipped');
      }
    }

    popup.querySelectorAll('[data-welcome-answer]').forEach(function (button) {
      button.addEventListener('click', function () {
        var answer = button.getAttribute('data-welcome-answer');
        if (answer === 'other') {
          button.classList.add('selected');
          popup.querySelector('.welcome-other').classList.add('open');
          document.getElementById('scgeWelcomeOtherText').focus();
          return;
        }
        finish(answer);
      });
    });
    popup.querySelector('[data-welcome-submit-other]').addEventListener('click', function () {
      finish('other', document.getElementById('scgeWelcomeOtherText').value.trim());
    });
    document.getElementById('scgeWelcomeOtherText').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        finish('other', this.value.trim());
      }
    });
    popup.querySelectorAll('[data-welcome-skip]').forEach(function (button) {
      button.addEventListener('click', function () { finish('skipped'); });
    });

    popup.classList.add('open');
    document.addEventListener('keydown', onKey);
    popup.querySelector('.welcome-choice').focus();
  })();
</script>
