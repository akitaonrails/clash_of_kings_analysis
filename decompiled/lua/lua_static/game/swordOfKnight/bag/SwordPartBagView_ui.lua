----------------------------
-- Author: Elex
-- Date: 2020-08-13 Thursday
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
local SwordPartBagView_ui = class("SwordPartBagView_ui")

--#ui propertys


--#function
function SwordPartBagView_ui:create(owner, viewType, paramTable)
	local ret = SwordPartBagView_ui.new()
	CustomUtility:DoRes(306, true)
	CustomUtility:LoadUi("SOKSwordPartBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SwordPartBagView_ui:initLang()
end

function SwordPartBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SwordPartBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SwordPartBagView_ui:onClickPart1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPart1", pSender, event)
end

function SwordPartBagView_ui:onClickPart2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPart2", pSender, event)
end

function SwordPartBagView_ui:onClickPart3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPart3", pSender, event)
end

function SwordPartBagView_ui:onClickPart4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPart4", pSender, event)
end

function SwordPartBagView_ui:onSelectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectBtnClick", pSender, event)
end

function SwordPartBagView_ui:onRButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton1Click", pSender, event)
end

function SwordPartBagView_ui:onRButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton2Click", pSender, event)
end

function SwordPartBagView_ui:onRButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton3Click", pSender, event)
end

function SwordPartBagView_ui:onRButton4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton4Click", pSender, event)
end

function SwordPartBagView_ui:onRButton5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton5Click", pSender, event)
end

function SwordPartBagView_ui:onRButton6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButton6Click", pSender, event)
end

function SwordPartBagView_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

function SwordPartBagView_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

function SwordPartBagView_ui:initTableView()
	TableViewSmoker:createView(self, "m_itemList", "game.swordOfKnight.bag.SwordPartBagCell", 1, 10, "SOKSwordPartBagCell")
end

function SwordPartBagView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SwordPartBagView_ui

