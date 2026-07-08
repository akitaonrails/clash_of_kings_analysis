----------------------------
-- Author: Elex
-- Date: 2026-03-18 Wednesday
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
local PaoKuMainLevelPopView_ui = class("PaoKuMainLevelPopView_ui")

--#ui propertys


--#function
function PaoKuMainLevelPopView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuMainLevelPopView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuMainLevelPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuMainLevelPopView_ui:initLang()
	LabelSmoker:setText(self.m_des1, "52441235")
	LabelSmoker:setText(self.m_des2, "134025")
	ButtonSmoker:setText(self.m_attackBtn, "10300004")
end

function PaoKuMainLevelPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuMainLevelPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuMainLevelPopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function PaoKuMainLevelPopView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

return PaoKuMainLevelPopView_ui

