----------------------------
-- Author: Elex
-- Date: 2021-05-28 Friday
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
local DragonWorldCupS4EntranceView_ui = class("DragonWorldCupS4EntranceView_ui")

--#ui propertys


--#function
function DragonWorldCupS4EntranceView_ui:create(owner, viewType, paramTable)
	local ret = DragonWorldCupS4EntranceView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4EntranceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupS4EntranceView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133111")
	LabelSmoker:setText(self.m_lblCourseTitle, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_text3, "182174")
	LabelSmoker:setText(self.m_lblFieldTitle, "52133142")
	LabelSmoker:setText(self.m_lblShopTitle, "52133143")
	LabelSmoker:setText(self.m_lblGuessTitle, "52133144")
	LabelSmoker:setText(self.m_lblSchedule, "10200465")
end

function DragonWorldCupS4EntranceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupS4EntranceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWorldCupS4EntranceView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onClickMainLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainLeft", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onClickMainRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainRight", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onControlClickS4Field(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS4Field", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onControlClickS4Shop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS4Shop", pSender, event)
end

function DragonWorldCupS4EntranceView_ui:onControlClickS4Guess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS4Guess", pSender, event)
end

return DragonWorldCupS4EntranceView_ui

