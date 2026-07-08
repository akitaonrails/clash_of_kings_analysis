----------------------------
-- Author: Elex
-- Date: 2017-07-26 15:06:40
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
local NicknameView_ui = class("NicknameView_ui")

--#ui propertys


--#function
function NicknameView_ui:create(owner, viewType)
	local ret = NicknameView_ui.new()
	CustomUtility:LoadUi("NEW_BattleReportMailNickname.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NicknameView_ui:initLang()
end

function NicknameView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NicknameView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NicknameView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function NicknameView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return NicknameView_ui

