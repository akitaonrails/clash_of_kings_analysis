----------------------------
-- Author: Elex
-- Date: 2021-03-22 Monday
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
local HeroGarrisonEnterView_ui = class("HeroGarrisonEnterView_ui")

--#ui propertys


--#function
function HeroGarrisonEnterView_ui:create(owner, viewType, paramTable)
	local ret = HeroGarrisonEnterView_ui.new()
	CustomUtility:LoadUi("HeroGarrisonEnterView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroGarrisonEnterView_ui:initLang()
	LabelSmoker:setText(self.m_recommendLabel, "52034896")
	ButtonSmoker:setText(self.m_btnHeroRecommend, "52034894")
	ButtonSmoker:setText(self.m_btnEquipRecommend, "52034895")
	ButtonSmoker:setText(self.m_forgingBtn, "119006")
	ButtonSmoker:setText(self.m_equipBagBtn, "102350")
end

function HeroGarrisonEnterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonEnterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGarrisonEnterView_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function HeroGarrisonEnterView_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function HeroGarrisonEnterView_ui:onAppointButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAppointButtonClick", pSender, event)
end

function HeroGarrisonEnterView_ui:onHeroButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroButtonClick", pSender, event)
end

function HeroGarrisonEnterView_ui:onClickHeroRecommend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroRecommend", pSender, event)
end

function HeroGarrisonEnterView_ui:onClickEquipRecommend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipRecommend", pSender, event)
end

function HeroGarrisonEnterView_ui:onClickForging(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickForging", pSender, event)
end

function HeroGarrisonEnterView_ui:onClickEquipBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipBag", pSender, event)
end

function HeroGarrisonEnterView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function HeroGarrisonEnterView_ui:initTableView()
	TableViewSmoker:createView(self, "m_heroListTableView", "game.hero.NewHeroGarrison.HeroGarrisonEnterHeadCell", 0, 10, "HeroGarrisonEnterHeadCell")
	TableViewSmoker:createView(self, "m_buffListTableView", "game.hero.NewHeroGarrison.HeroGarrisonEnterLabelCell", 1, 2, "HeroGarrisonEnterLabelCell")
end

function HeroGarrisonEnterView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroGarrisonEnterView_ui

