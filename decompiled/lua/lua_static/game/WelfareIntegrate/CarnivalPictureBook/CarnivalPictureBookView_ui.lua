----------------------------
-- Author: Elex
-- Date: 2023-01-09 Monday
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
local CarnivalPictureBookView_ui = class("CarnivalPictureBookView_ui")

--#ui propertys


--#function
function CarnivalPictureBookView_ui:create(owner, viewType, paramTable)
	local ret = CarnivalPictureBookView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("CarnivalPictureBookView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CarnivalPictureBookView_ui:initLang()
	LabelSmoker:setText(self.m_lblTips1, "52246923")
	LabelSmoker:setText(self.m_lblNum2, "52246925")
	LabelSmoker:setText(self.m_lblNum3, "101551")
	LabelSmoker:setText(self.m_lblNum4, "3200096")
	LabelSmoker:setText(self.m_lblNum5, "52246924")
	LabelSmoker:setText(self.m_lblRwdDes, "52246926")
	LabelSmoker:setText(self.m_lblUnlockDes, "52246927")
end

function CarnivalPictureBookView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CarnivalPictureBookView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CarnivalPictureBookView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function CarnivalPictureBookView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function CarnivalPictureBookView_ui:onClickPicInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicInfo", pSender, event)
end

function CarnivalPictureBookView_ui:onClickBtnUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUnlock", pSender, event)
end

function CarnivalPictureBookView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function CarnivalPictureBookView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function CarnivalPictureBookView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function CarnivalPictureBookView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardTableView", "game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookRewardNode", 0, 5, "CarnivalPictureBookRewardNode")
end

function CarnivalPictureBookView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CarnivalPictureBookView_ui

