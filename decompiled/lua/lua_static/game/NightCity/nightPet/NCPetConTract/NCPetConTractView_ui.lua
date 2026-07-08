----------------------------
-- Author: Elex
-- Date: 2026-05-27 Wednesday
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
local NCPetConTractView_ui = class("NCPetConTractView_ui")

--#ui propertys


--#function
function NCPetConTractView_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractView_ui.new()
	CustomUtility:LoadUi("NCPetConTractView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetConTractView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52237295")
	LabelSmoker:setText(self.m_lbTip, "52237389")
	LabelSmoker:setText(self.m_lb6, "52237296")
	ButtonSmoker:setText(self.m_btnUnlock, "52236991")
	ButtonSmoker:setText(self.m_btnCompose, "52237122")
	ButtonSmoker:setText(self.m_btnOneClick, "52237121")
	MarqueeSmoker:setText(self.m_pMarquee143, "52237294")
end

function NCPetConTractView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetConTractView_ui:onClickBtnGoCall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoCall", pSender, event)
end

function NCPetConTractView_ui:onClickBtnUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUnlock", pSender, event)
end

function NCPetConTractView_ui:onClickBtnCompose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCompose", pSender, event)
end

function NCPetConTractView_ui:onClickBtnOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOneClick", pSender, event)
end

function NCPetConTractView_ui:onClickBtnStopOrFinish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnStopOrFinish", pSender, event)
end

function NCPetConTractView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbReward", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 3, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_tbUse", "game.NightCity.nightPet.NCPetConTract.NCPetConTractUseCell", 0, 6, "NCPetConTractUseCell")
end

function NCPetConTractView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetConTractView_ui

