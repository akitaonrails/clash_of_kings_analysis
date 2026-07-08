----------------------------
-- Author: Elex
-- Date: 2020-09-30 Wednesday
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
local AlchemyHouseView_ui = class("AlchemyHouseView_ui")

--#ui propertys


--#function
function AlchemyHouseView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyHouseView_ui.new()
	CustomUtility:LoadUi("AlchemyHouseView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AlchemyHouseView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "9711376")
	ButtonSmoker:setText(self.m_makeBtn, "9711375")
end

function AlchemyHouseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyHouseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyHouseView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AlchemyHouseView_ui:onClickAddMultiple(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddMultiple", pSender, event)
end

function AlchemyHouseView_ui:onClickPutSpecialTool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutSpecialTool", pSender, event)
end

function AlchemyHouseView_ui:onClickMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMake", pSender, event)
end

function AlchemyHouseView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function AlchemyHouseView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function AlchemyHouseView_ui:initTableView()
	TableViewSmoker:createView(self, "m_modelTable", "game.workShop.AlchemyHouseModelCell", 1, 5, "AlchemyHouseModelCell")
end

function AlchemyHouseView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AlchemyHouseView_ui

