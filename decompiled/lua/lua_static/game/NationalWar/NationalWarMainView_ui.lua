----------------------------
-- Author: Elex
-- Date: 2021-11-25 Thursday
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
local NationalWarMainView_ui = class("NationalWarMainView_ui")

--#ui propertys


--#function
function NationalWarMainView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarMainView_ui.new()
	CustomUtility:LoadUi("NationalWarMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarMainView_ui:initLang()
	LabelSmoker:setText(self.m_lblFightArea, "9200777")
	LabelSmoker:setText(self.m_lblExplore, "9200775")
	LabelSmoker:setText(self.m_lblKingBuff, "9200776")
	LabelSmoker:setText(self.m_titleTxt, "9200774")
	LabelSmoker:setText(self.m_lblExploreDes, "9200778")
	LabelSmoker:setText(self.m_lblKingBuffDes, "9200845")
	LabelSmoker:setText(self.m_lblNoKingBuffDes, "140179")
end

function NationalWarMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarMainView_ui:onBtnFightArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnFightArea", pSender, event)
end

function NationalWarMainView_ui:onBtnExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnExplore", pSender, event)
end

function NationalWarMainView_ui:onBtnKingBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnKingBuff", pSender, event)
end

function NationalWarMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NationalWarMainView_ui:onBtnExploreTaskInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnExploreTaskInfo", pSender, event)
end

function NationalWarMainView_ui:onBtnKingBuffInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnKingBuffInfo", pSender, event)
end

function NationalWarMainView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function NationalWarMainView_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function NationalWarMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_exploreTaskTableView", "game.NationalWar.NationalWarExploreTaskCell", 1, 4, "NationalWarExploreTaskCell")
	TableViewSmoker:createView(self, "m_kingBuffTableView", "game.NationalWar.NationalWarPrepareTaskCell", 1, 4, "NationalWarPrepareTaskCell")
	TableViewSmoker:createView(self, "m_fightPeriodTableView", "game.NationalWar.NationalWarFightPeriodCell", 1, 4, "NationalWarFightPeriodCell")
end

function NationalWarMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarMainView_ui

