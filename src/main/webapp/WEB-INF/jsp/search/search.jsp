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
    width: 400px;
  }
  /* "AI Mode": ask the SCGE AI Assistant, starting with the text in the search box */
  #aiModeBtn {
    white-space: nowrap;
    border-radius: 0 999px 999px 0;
    background: #eef3fb;
    color: #1a4f9c;
    font-weight: 500;
    border-left: 1px solid #d6e0ef;
  }
  #aiModeBtn:hover {
    background: #dde8f8;
  }
  #aiModeBtn i {
    margin-right: 4px;
  }
</style>
<div class="autocomplete-container">
<form id="searchForm" class="form-inline my-2 my-lg-0 " action="/platform/data/search/">
  <div class="input-group md-form form-sm form-2 pl-0">

    <input class="form-control form-control-sm form-container-sm amber-border" id="commonSearchTerm" name="searchTerm" type="text" placeholder="Search SCGE Platform.." aria-label="Search" required maxlength="100">
    <div class="input-group-append">
            <button class="input-group-text  lighten-3 btn btn-light btn-sm" id="basic-text1" type="submit"><i class="fas fa-search text-grey" aria-hidden="true"></i></button>
            <button class="input-group-text btn btn-sm" id="aiModeBtn" type="button" title="Ask the SCGE AI Assistant"><i class="fa-solid fa-wand-magic-sparkles" aria-hidden="true"></i>AI Mode</button>
    </div>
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
