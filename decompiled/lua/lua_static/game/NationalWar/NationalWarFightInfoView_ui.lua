----------------------------
-- Author: Elex
-- Date: 2019-06-17 Monday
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
local NationalWarFightInfoView_ui = class("NationalWarFightInfoView_ui")

--#ui propertys


--#function
function NationalWarFightInfoView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarFightInfoView_ui.new()
	CustomUtility:LoadUi("NationalWarFightInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarFightInfoView_ui:initLang()
end

function NationalWarFightInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarFightInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarFightInfoView_ui:onBtnAltar1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAltar1", pSender, event)
end

function NationalWarFightInfoView_ui:onBtnAltar2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAltar2", pSender, event)
end

function NationalWarFightInfoView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function NationalWarFightInfoView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NationalWarFightInfoView_ui:onControlButtonFightInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonFightInfo", pSender, event)
end

function NationalWarFightInfoView_ui:onClickBackToOwn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackToOwn", pSender, event)
end

function NationalWarFightInfoView_ui:onControlButtonPointsInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonPointsInfo", pSender, event)
end

function NationalWarFightInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_fightListTableView", "game.NationalWar.NationalWarFightServerCell", 1, 8, "NationalWarFightServerCell")
	TableViewSmoker:createView(self, "m_scoreListTableView", "game.activity.consumePoint.ConsumeActivityPointCell", 0, 8, "ConsumeActivityPointCell")
end

function NationalWarFightInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarFightInfoView_ui

