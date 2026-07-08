----------------------------
-- Author: Elex
-- Date: 2022-08-02 Tuesday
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
local CityStyleView_ui = class("CityStyleView_ui")

--#ui propertys


--#function
function CityStyleView_ui:create(owner, viewType, paramTable)
	local ret = CityStyleView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(601, true)
	CustomUtility:LoadUi("CityStyleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityStyleView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF81, "683815")
	LabelSmoker:setText(self.m_titleLabel, "683814")
	ButtonSmoker:setText(self.m_btnSelect, "683826")
end

function CityStyleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityStyleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CityStyleView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function CityStyleView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CityStyleView_ui:onClickAccount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAccount", pSender, event)
end

return CityStyleView_ui

