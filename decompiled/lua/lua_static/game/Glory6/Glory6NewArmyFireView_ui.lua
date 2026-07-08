----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local Glory6NewArmyFireView_ui = class("Glory6NewArmyFireView_ui")

--#ui propertys


--#function
function Glory6NewArmyFireView_ui:create(owner, viewType, paramTable)
	local ret = Glory6NewArmyFireView_ui.new()
	CustomUtility:LoadUi("FireSoldierViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6NewArmyFireView_ui:initLang()
	ButtonSmoker:setText(self.m_fireBtn, "102135")
end

function Glory6NewArmyFireView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6NewArmyFireView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6NewArmyFireView_ui:onFireBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFireBtnClick", pSender, event)
end

function Glory6NewArmyFireView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function Glory6NewArmyFireView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return Glory6NewArmyFireView_ui

