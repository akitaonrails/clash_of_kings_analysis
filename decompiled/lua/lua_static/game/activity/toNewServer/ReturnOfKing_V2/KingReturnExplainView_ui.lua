----------------------------
-- Author: Elex
-- Date: 2018-11-08 Thursday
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
local KingReturnExplainView_ui = class("KingReturnExplainView_ui")

--#ui propertys


--#function
function KingReturnExplainView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnExplainView_ui.new()
	CustomUtility:LoadUi("KingReturnExplainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnExplainView_ui:initLang()
end

function KingReturnExplainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnExplainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnExplainView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function KingReturnExplainView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return KingReturnExplainView_ui

