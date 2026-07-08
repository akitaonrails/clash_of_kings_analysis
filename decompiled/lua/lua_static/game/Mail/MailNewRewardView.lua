local MailNewRewardView = class("MailNewRewardView", function() return PopupBaseView:create() end)

function MailNewRewardView.create(mailInfo, param)
    local view = MailNewRewardView.new()
    Drequire("game.Mail.MailNewRewardView_ui"):create(view, 5)
    if view:initView(mailInfo, param) == false then
        return nil
    end
    return view
end

function MailNewRewardView:initView(mailInfo,param)
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.m_param = param
    self.isGetReward = false

    registerTouchHandler(self)
    CCLoadSprite:call("loadDynamicResourceByName", "mailBanner_face")
    local mailType = self.mailInfo:getProperty("type")
    local mailTitle = self.mailInfo:getProperty("title")
    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    local content = mailInfo:getProperty("contents")
    local vector = string.split(content,"|")
    
    self.ui.m_labelTitle:setString(mailTitle)
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))

    local showDesc = true
    local showSubTitle2 = true
    if self.m_param and self.m_param.showType == 1 then
        showDesc = false
        showSubTitle2 = false
    end
    self.ui.m_nodeDesc:setVisible(showDesc)
    local rewardContentY = self.ui.m_rewardContent:getPositionY()
    if showDesc then
        self.ui.m_labelDesc1:setString(CC_CMDITOA(tonumber(vector[3])))
        self.ui.m_labelDesc2:setString(vector[4])
        self.ui.m_labelDesc1:setPositionX(self.ui.m_labelDescTxt1:getPositionX() + self.ui.m_labelDescTxt1:getContentSize().width+5)
        self.ui.m_labelDesc2:setPositionX(self.ui.m_labelDescTxt2:getPositionX() + self.ui.m_labelDescTxt2:getContentSize().width+5)
    else
        rewardContentY = self.ui.m_nodeDesc:getPositionY()
    end
    if not showSubTitle2 then
        self.ui.m_subTitleLabelBg2:setVisible(false)
        self.ui.m_subTitleLabel2:setVisible(false)
        rewardContentY = rewardContentY + 46
    end
    self.ui.m_rewardContent:setPositionY(rewardContentY)

    local desc = getLang(vector[1])
    if #vector > 1 then
        desc = getLang(vector[1],CC_CMDITOA(vector[2]))
    end
    self.ui.m_rewardDesc:setString(desc)
    local tempHeight = self.ui.m_rewardDesc:getContentSize().height
    if tempHeight > 95 then
        local offsetY = tempHeight - 95
        self.ui.m_rewardNode:setPositionY(self.ui.m_rewardDesc:getPositionY() - offsetY)
    end
    
    if self.mailInfo:getProperty("isReadContent") then
        self:refreshView()
    else
        MailController:call("readMailFromServer", mailUid, tostring(mailType))
        GameController:call("getInstance"):call("showWaitInterface")
    end

    self.ui.m_nodeArrow:setVisible(false)
    if isFunOpenByKey("mail_optimize") then
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.ui.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowRight:setVisible(false)
                end
            end
        end
    end
    return true
end

function MailNewRewardView:refreshView()
    self:refreshReward()
    if self.isGetReward or self.mailInfo:getProperty("rewardStatus") ~= 0 then
        self.ui.btnReward:setEnabled(false)
    end
end

function MailNewRewardView:refreshReward()
    local rewardId = self.mailInfo:getProperty("rewardId")
    if string.isNilOrEmpty(rewardId) ~= false then
        return
    end
    local rewardList = string.split(rewardId, "|")
    local cellW = 120
    local iconSize = 94
    local iconBgSize = 90
    local layerBgHeight = #rewardList * cellW
    for k,v in ipairs(rewardList or {}) do
        if string.isNilOrEmpty(v) == false then
            local rewardDetail = string.split(v, ",")
            local rewardType
            local itemId
            local num
            if #rewardDetail >= 3 then
                rewardType = RewardController:call("getTypeByName", tostring(rewardDetail[1]))
                itemId = rewardDetail[2]
                if rewardDetail[1] == "goods" then
                    rewardType = getRewardType(itemId)
                end
                num = rewardDetail[3]
            end
            local info = {
                type = rewardType,
                value = {
                    id = itemId,
                    num = rewardDetail[3],
                }
            }

            local cell = cc.Layer:create()
            Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
            LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
            cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
            cell:setScale(0.8)

            cell:setPositionX(cellW * (k-1))
            cell:setPositionY(-8)
            self.ui.m_nodeList:addChild(cell)
        end
    end       
end

function MailNewRewardView:onGetReward(param)
    self.isGetReward = true
    MailController:call("getInstance"):call("mailGetReward", self.mailInfo:getProperty("uid"), self.mailInfo:getProperty("type"))
end

function MailNewRewardView:createTableView()
    if self.rewardsTableView == nil then
        self.ui.m_nodeList:removeAllChildren()
        local tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.ui.m_nodeList:addChild(tableView)
        tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        tableView:setDelegate()
        tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        tableView:registerScriptHandler(function(tab, idx) return self:cellsInRewardsTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        tableView:reloadData()
        self.rewardsTableView = tableView
    end
end

function MailNewRewardView:cellSizeForTable(tab, idx)
    return 534,125
end

function MailNewRewardView:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = MailBattleBossReportRankCell.new()
    end

    cell:refreshCell(self.m_rankData[idx],idx)
  
    return cell
end

function MailNewRewardView:cellsInRewardsTableView(tab, idx)
    local count =  #self.m_rankData 
    return count
end

function MailNewRewardView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
end

function MailNewRewardView:onExit()
    unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
end

-- 点击删除邮件
function MailNewRewardView:onClickBtnDelete()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    if self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.mailInfo:getProperty("save") ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end
    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.mailInfo:getProperty("uid"), tostring(self.mailInfo:getProperty("type")))
        PopupViewController:call("goBackPopupView")
    end ), false)
end

function MailNewRewardView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailNewRewardView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailNewRewardView:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

return MailNewRewardView
