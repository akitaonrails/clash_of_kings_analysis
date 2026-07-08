----------------------------
-- Author: Elex
-- Date: 2017-06-02 Friday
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
local UserRewardView_ui = class("UserRewardView_ui")

--#ui propertys


--#function
function UserRewardView_ui:create(owner, viewType)
	local ret = UserRewardView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("UserRewardView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function UserRewardView_ui:initLang()
end

function UserRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UserRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UserRewardView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function UserRewardView_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function UserRewardView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function UserRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.UserReward.UserRewardCell", 1, 4, "UserRewardCell")
end

function UserRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return UserRewardView_ui

