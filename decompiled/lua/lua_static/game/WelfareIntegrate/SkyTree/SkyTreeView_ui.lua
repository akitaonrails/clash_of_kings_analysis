----------------------------
-- Author: Elex
-- Date: 2024-05-07 Tuesday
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
local SkyTreeView_ui = class("SkyTreeView_ui")

--#ui propertys


--#function
function SkyTreeView_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyTreeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF62, "52666704")
	LabelSmoker:setText(self.m_lbBtn, "52665753")
end

function SkyTreeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function SkyTreeView_ui:onClickPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreview", pSender, event)
end

function SkyTreeView_ui:onClickAdvance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvance", pSender, event)
end

function SkyTreeView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function SkyTreeView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function SkyTreeView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return SkyTreeView_ui

