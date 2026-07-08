----------------------------
-- Author: Elex
-- Date: 2025-07-17 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local ShareExportPngView_ui = class("ShareExportPngView_ui")

--#ui propertys


--#function
function ShareExportPngView_ui:create(owner, viewType, paramTable)
	local ret = ShareExportPngView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("ShareExportPngViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ShareExportPngView_ui:initLang()
end

function ShareExportPngView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ShareExportPngView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ShareExportPngView_ui:onFbClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFbClick", pSender, event)
end

function ShareExportPngView_ui:onWeixinChatClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeixinChatClick", pSender, event)
end

function ShareExportPngView_ui:onWeixinClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeixinClick", pSender, event)
end

function ShareExportPngView_ui:onWeiboClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeiboClick", pSender, event)
end

function ShareExportPngView_ui:onSaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSaveClick", pSender, event)
end

function ShareExportPngView_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

function ShareExportPngView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function ShareExportPngView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return ShareExportPngView_ui

