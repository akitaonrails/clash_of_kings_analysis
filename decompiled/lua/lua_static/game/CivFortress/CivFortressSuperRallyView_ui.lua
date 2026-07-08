----------------------------
-- Author: Elex
-- Date: 2019-07-03 Wednesday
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
local CivFortressSuperRallyView_ui = class("CivFortressSuperRallyView_ui")

--#ui propertys


--#function
function CivFortressSuperRallyView_ui:create(owner, viewType, paramTable)
	local ret = CivFortressSuperRallyView_ui.new()
	CustomUtility:LoadUi("CivFortressSuperRallyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortressSuperRallyView_ui:initLang()
end

function CivFortressSuperRallyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortressSuperRallyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortressSuperRallyView_ui:onClickBtnDiyHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDiyHelp", pSender, event)
end

function CivFortressSuperRallyView_ui:onAddItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItem", pSender, event)
end

function CivFortressSuperRallyView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function CivFortressSuperRallyView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function CivFortressSuperRallyView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function CivFortressSuperRallyView_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

return CivFortressSuperRallyView_ui

