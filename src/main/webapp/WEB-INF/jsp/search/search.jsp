<%--
  Created by IntelliJ IDEA.
  User: jthota
  Date: 2/14/2025
  Time: 3:48 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<style>
  .autocomplete-container {
    flex: 0 0 auto;
    width: 440px;
  }
  #searchForm {
    width: 100%;
  }
  /* One rounded search box with the search button and the "AI Mode" pill inside it */
  .scge-search-box {
    display: flex;
    align-items: center;
    width: 100%;
    background: #fff;
    border: 1px solid #ccd3dd;
    border-radius: 999px;
    padding: 3px 4px 3px 16px;
    box-shadow: 0 1px 3px rgba(15, 35, 70, 0.08);
    transition: border-color 0.15s, box-shadow 0.15s;
  }
  .scge-search-box:focus-within {
    border-color: #1a66d2;
    box-shadow: 0 0 0 3px rgba(26, 102, 210, 0.12);
  }
  .scge-search-box input {
    flex: 1;
    min-width: 0;
    border: none;
    outline: none;
    background: transparent;
    font-size: 0.9rem;
    color: #1f2933;
    padding: 4px 0;
  }
  .scge-search-box .scge-search-btn {
    border: none;
    background: transparent;
    color: #6b7684;
    padding: 4px 10px;
    cursor: pointer;
  }
  .scge-search-box .scge-search-btn:hover {
    color: #1a4f9c;
  }
  /* "AI Mode": ask the SCGE AI Assistant, starting with the text in the search box */
  .scge-search-box .scge-ai-pill {
    border: none;
    border-radius: 999px;
    background: #eef3fb;
    color: #1a4f9c;
    font-weight: 500;
    font-size: 0.85rem;
    padding: 5px 12px;
    white-space: nowrap;
    cursor: pointer;
  }
  .scge-search-box .scge-ai-pill:hover {
    background: #dde8f8;
  }
  .scge-search-box .scge-ai-pill i {
    margin-right: 5px;
  }
</style>
<div class="autocomplete-container">
<form id="searchForm" class="form-inline my-2 my-lg-0 " action="/platform/data/search/">
  <div class="scge-search-box">
    <input id="commonSearchTerm" name="searchTerm" type="text" placeholder="Search SCGE Platform.." aria-label="Search" required maxlength="100">
    <button class="scge-search-btn" id="basic-text1" type="submit" title="Search"><i class="fas fa-search" aria-hidden="true"></i></button>
    <button class="scge-ai-pill" id="aiModeBtn" type="button" title="Ask the SCGE AI Assistant"><i class="fa-solid fa-wand-magic-sparkles" aria-hidden="true"></i>AI Mode</button>
  </div>
</form>
</div>
<script>
  // Open the AI Assistant; text in the search box becomes its first question
  document.getElementById('aiModeBtn').addEventListener('click', function () {
    var question = document.getElementById('commonSearchTerm').value.trim();
    window.open('/assistant/chat' + (question ? '?q=' + encodeURIComponent(question) : ''), '_blank');
  });
</script>
