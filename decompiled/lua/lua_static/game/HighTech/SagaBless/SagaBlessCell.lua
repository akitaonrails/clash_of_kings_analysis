-- 贤者赐福cell
local SagaBlessCell = class("SagaBlessCell", cc.TableViewCell)

function SagaBlessCell:create()
    local cell = SagaBlessCell.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingCell_ui"):create(cell, 0)
    self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
    return cell
end

function SagaBlessCell:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView1", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
    TableViewSmoker:createView(self.ui, "m_listTableView2", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
    TableViewSmoker:createView(self.ui, "m_listTableView3", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
end

function SagaBlessCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, _lang("107516"))
    local taskName = self.sbCtrl:getTaskName(self.info.missionId)
    self.ui.m_titleLabel1:setString(taskName)
    self.ui.m_titleLabel3:setString(CC_CMDITOA(atoi(self.info.value)) .. "/" .. CC_CMDITOA(atoi(self.info.needTimes)))

    self.ui.m_btnGet1:setEnabled(true)
    self.ui.m_btnGet2:setEnabled(true)
    self.ui.m_btnGet3:setEnabled(true)
    self:setRewardIcon(1)
    self:setRewardIcon(2)
    self:setRewardIcon(3)

    local rd2CanGet = self.info.status ~= "0" and self.info.status2 ~= "2" and self.sbCtrl.isHighUnlock == true
    local rd3CanGet = self.info.status ~= "0" and self.info.status3 ~= "2" and self.sbCtrl.isSuperUnlock == true
    self.ui.m_nodeLocked:setVisible(self.info.status == "0")
    self.ui.m_nodeCanReward:setVisible(self.info.status == "1")
    self.ui.m_nodeRewarded:setVisible(self.info.status == "2")
    self.ui.m_titleLabel3:setColor(cc.c3b(255, 255, 255))
    self.ui.m_nodeGet1:setVisible(self.info.status == "1")
    
    self.ui.m_nodeGet2:setVisible(rd2CanGet)
    self.ui.m_nodeGet3:setVisible(rd3CanGet)

    self.ui.m_listNode1:setPositionY(self.info.status == "1" and 90 or 67)
    self.ui.m_listNode2:setPositionY(rd2CanGet and 90 or 67)
    self.ui.m_listNode3:setPositionY(rd3CanGet and 90 or 67)
    
    self.ui.m_titleLabel2:setPositionX(595 - self.ui.m_titleLabel3:getContentSize().width)
end

function SagaBlessCell:onClickBtnGet1()
    self:forbiddenAllBtn()
	self.sbCtrl:reqBlessingBatchReward(self.info.missionId)
end

function SagaBlessCell:onClickBtnGet2()
    self:forbiddenAllBtn()
	self.sbCtrl:reqBlessingBatchReward(self.info.missionId)
end

function SagaBlessCell:onClickBtnGet3()
    self:forbiddenAllBtn()
	self.sbCtrl:reqBlessingBatchReward(self.info.missionId)
end

function SagaBlessCell:forbiddenAllBtn()
    self.ui.m_btnGet1:setEnabled(false)
    self.ui.m_btnGet2:setEnabled(false)
    self.ui.m_btnGet3:setEnabled(false)
end

function SagaBlessCell:onEnter()
	
end

function SagaBlessCell:onExit()
	
end

function SagaBlessCell:getRewardDataByType(type)
    local rewardArr = {}
    local tab = self.info.tab
    if type == 1 then 
        rewardArr = self.info.rewardArray
    elseif type == 2 then 
        rewardArr = self.info.rewardArray2
    else
        rewardArr = self.info.rewardArray3
    end
    for k=1, #rewardArr do
        rewardArr[k].rdType = type
        if type == 2 then
            if self.sbCtrl.isHighUnlock == false then
                rewardArr[k].rdStatus = "0" -- 未解锁
                -- 成就赐福下次上线时领完的不需要购买
                if tab == 3 and self.info.status2 == "2" then 
                    rewardArr[k].rdStatus = "2"
                end
            else
                if self.info.status2 ~= "2" then
                    rewardArr[k].rdStatus = "1"
                else
                    rewardArr[k].rdStatus = self.info.status2
                end
            end
            rewardArr[k].view = self.ui.m_listTableView2
        elseif type == 3 then
            if self.sbCtrl.isSuperUnlock == false then
                rewardArr[k].rdStatus = "0" -- 未解锁
                -- 成就赐福下次上线时领完的不需要购买
                if tab == 3 and self.info.status3 == "2" then 
                    rewardArr[k].rdStatus = "2"
                end
            else
                if self.info.status3 ~= "2" then
                    rewardArr[k].rdStatus = "1"
                else
                    rewardArr[k].rdStatus = self.info.status3
                end
            end
            rewardArr[k].view = self.ui.m_listTableView3
        else
            rewardArr[k].rdStatus = self.info.status
            rewardArr[k].view = self.ui.m_listTableView1
        end
    end
    return rewardArr
end

function SagaBlessCell:setRewardIcon(type)
    local rwdData = self:getRewardDataByType(type)
    self.ui:setTableViewDataSource("m_listTableView" .. type, rwdData)
end

return SagaBlessCell