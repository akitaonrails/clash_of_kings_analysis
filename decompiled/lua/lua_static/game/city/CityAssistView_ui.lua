----------------------------
-- Author: Elex
-- Date: 2019-10-14 Monday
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
local CityAssistView_ui = class("CityAssistView_ui")

--#ui propertys


--#function
function CityAssistView_ui:create(owner, viewType, paramTable)
	local ret = CityAssistView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("CityAssistView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityAssistView_ui:initLang()
	LabelSmoker:setText(self.m_labelDesc, "660580")
	LabelSmoker:setText(self.m_pLabelTTF52, "660581")
	LabelSmoker:setText(self.m_labelWoking, "10010074")
	ButtonSmoker:setText(self.m_btnWork, "660582")
end

function CityAssistView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityAssistView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CityAssistView_ui:onClickBtnHp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHp", pSender, event)
end

function CityAssistView_ui:onClickBtnCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCard", pSender, event)
end

function CityAssistView_ui:onClickBtnWork(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnWork", pSender, event)
end

return CityAssistView_ui

