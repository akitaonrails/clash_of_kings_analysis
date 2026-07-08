-- 贤者赐福每日赐福找回奖励cell
local SagaBlessGetHistoryRewardCell = class("SagaBlessGetHistoryRewardCell", cc.TableViewCell)

function SagaBlessGetHistoryRewardCell:create()
    local cell = SagaBlessGetHistoryRewardCell.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingGetHistoryRewardCell_ui"):create(cell, 0)
    return cell
end

function SagaBlessGetHistoryRewardCell:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView1", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
    TableViewSmoker:createView(self.ui, "m_listTableView2", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
    TableViewSmoker:createView(self.ui, "m_listTableView3", "game.HighTech.SagaBless.SagaBlessRewardCell", 0, 0, "AncestorsBlessingRewardCell")
end

function SagaBlessGetHistoryRewardCell:refreshCell(info, idx)
    self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
    self.info = info
    self.idx = idx
    self.ui.m_lblTips1:setString(getLang("106036", atoi(self.info.day)))
    self.ui.m_lblTips2:setString(getLang("624942", CC_CMDITOA(atoi(self.info.value)) ,CC_CMDITOA(atoi(self.info.needTimes))))
    self.rd2CanGet = 0
    self.rd3CanGet = 0
    self.rwData = {}
    for k=1, 3 do
        self.ui["m_lbl" .. k]:setString(getLang(self.info.titleArr[k]))
        self.ui["m_btn" .. k]:setEnabled(false)
        self.ui["m_btnExt" .. k]:setVisible(false)
        self.ui["m_lblGold" .. k .."_3"]:setVisible(false)
        self:setRewardIcon(k)
    end
    if self.info.status1 == "0" then -- 未完成
        for k=1, 3 do
            self.ui["m_lblGold" .. k .."_3"]:setVisible(true)
            self.ui["m_lblGold" .. k .."_3"]:setString(getLang("115306"))
        end
    else
        self.ui.m_btn1:setEnabled(self.info.status1 == "1")
        self.ui.m_lblGold1_3:setVisible(true)
        if self.info.status1 == "1" then
            self.ui.m_lblGold1_3:setString(getLang("624944"))
        else
            self.ui.m_lblGold1_3:setString(getLang("140238"))
        end
        
        if self.info.status2 == "2" then
            self.ui.m_lblGold2_3:setVisible(true)
            self.ui.m_lblGold2_3:setString(getLang("140238"))
        else
            self.ui.m_btn2:setEnabled(true)
            if self.info.isHighUnlock then -- 花金币领奖
                self.ui.m_btnExt2:setVisible(true)
                self.ui.m_lblGold2_1:setString(getLang("624945"))
                self.ui.m_lblGold2_2:setString(self.info.needGold2)
                self.rd2CanGet = 1 
            else -- 解锁
                self.rd2CanGet = 2 
                self.ui.m_lblGold2_3:setVisible(true)
                self.ui.m_lblGold2_3:setString(getLang("169869"))
            end
        end

        if self.info.status3 == "2" then
            self.ui.m_lblGold3_3:setVisible(true)
            self.ui.m_lblGold3_3:setString(getLang("140238"))
        else
            self.ui.m_btn3:setEnabled(true)
            if self.info.isSuperUnlock then -- 花金币领奖
                self.ui.m_btnExt3:setVisible(true)
                self.ui.m_lblGold3_1:setString(getLang("624945"))
                self.ui.m_lblGold3_2:setString(self.info.needGold3)
                self.rd3CanGet = 1 
            else -- 解锁
                self.rd3CanGet = 2 
                self.ui.m_lblGold3_3:setVisible(true)
                self.ui.m_lblGold3_3:setString(getLang("169869"))
            end
        end
    end

    for k, v in ipairs(self.rwData) do
        if table.isNilOrEmpty(v) then
            self.ui["m_btn" .. k]:setEnabled(false)
        end
    end
    
end

function SagaBlessGetHistoryRewardCell:onEnter()
	
end

function SagaBlessGetHistoryRewardCell:onExit()
	
end

function SagaBlessGetHistoryRewardCell:setRewardIcon(type)
    local tempData = self.info["rdTbl" .. type]
    local souceData = {}
    for k, v in pairs(tempData) do
        v.rdType = 0
        v.rdStatus = ""
        table.insert(souceData, #souceData+1, v)
    end
    self.ui:setTableViewDataSource("m_listTableView" .. type, souceData)
    self.rwData[type] = souceData
end

function SagaBlessGetHistoryRewardCell:onClickBtn1()
    local params = {
        day = atoi(self.info.day),
        type = 1
    }
    self.sbCtrl:requestGetDailyHistoryReward(params)
end

function SagaBlessGetHistoryRewardCell:onClickBtn2()
    if self.rd2CanGet == 2 then
        local view = Drequire("game.HighTech.SagaBless.SagaBlessPayView").create()
        PopupViewController:addPopupView(view)
    else
        local params = {
            day = atoi(self.info.day),
            type = 2
        }
        self.sbCtrl:requestGetDailyHistoryReward(params)
    end
end

function SagaBlessGetHistoryRewardCell:onClickBtn3()
    if self.rd3CanGet == 2 then
        local view = Drequire("game.HighTech.SagaBless.SagaBlessPayView").create()
        PopupViewController:addPopupView(view)
    else
        local params = {
            day = atoi(self.info.day),
            type = 3
        }
        self.sbCtrl:requestGetDailyHistoryReward(params)
    end
end

return SagaBlessGetHistoryRewardCell