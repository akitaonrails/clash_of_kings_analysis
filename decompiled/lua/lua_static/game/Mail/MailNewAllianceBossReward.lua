--[[ 
    通用邮件
    @author: Awen
    @date: 2020-06-15
 ]]
local MailBattleBossReward = class("MailBattleBossReward", function() return PopupBaseView:create() end)
local json = require("CommonLib.dkjson")

function MailBattleBossReward.create(mailInfo)
    local view = MailBattleBossReward.new()
    Drequire("game.Mail.MailNewAllianceBossReward_ui"):create(view, 5)
    if view:initView(mailInfo) == false then
        return nil
    end
    return view
end

function MailBattleBossReward:initView(mailInfo)
    -- Dprint("MailBattleBossReward:initView")
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.isGetReward = false

    registerTouchHandler(self)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)
    local ctrl = require("game.allianceBossNew.NewAllianceBossController").getInstance()
    self.isGetReward = false
    local mailType = self.mailInfo:getProperty("type")
    local mailTitle = self.mailInfo:getProperty("title")
    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    local content = mailInfo:getProperty("contents")
    local vector = string.split(content,"|")
    local name = ""
    if #vector >= 5 then
        local time = CCCommonUtilsForLua:call("timeStampToDate", tonumber(vector[2])/1000)
        local cofing = ctrl:getTerritoryConfig()
        for k, v in pairs(cofing) do
            if tonumber(v.index) == tonumber(vector[5]) then
                name = getLang(v.name)
                break
            end
        end
         --self.ui.m_desLab:setString(getLang(vector[1],time,bossName))
    end

    -- 标题2
    self.ui.m_labelTitle:setString(mailTitle)
    -- 日期
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))

    self.ui.m_damagPpoints:setString(getLang("52793293"))
    self.ui.m_damagPpoints1:setString(getLang("52793294"))
    self.ui.m_damageValue:setString(CC_CMDITOA(tonumber(vector[3])))
    self.ui.m_assembliesNum:setString(vector[4])
    self.ui.m_assembliesNum:setPositionX(self.ui.m_damagPpoints:getPositionX() + self.ui.m_damagPpoints:getContentSize().width+5)
    self.ui.m_damageValue:setPositionX(self.ui.m_damagPpoints1:getPositionX() + self.ui.m_damagPpoints1:getContentSize().width+5)
    self.ui.m_pLabelTTF19:setString(getLang("52793295",name,CC_CMDITOA(tonumber(vector[3])),vector[2]))


    if self.mailInfo:getProperty("isReadContent") then
        self:refreshView()
    else
        MailController:call("readMailFromServer", mailUid, tostring(mailType))
        GameController:call("getInstance"):call("showWaitInterface")
    end

   local rewardId = self.mailInfo:getProperty("rewardId")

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

function MailBattleBossReward:refreshView()
 

    --self:createTableView()
    self:createReward()
    if self.isGetReward or self.mailInfo:getProperty("rewardStatus") ~= 0 then
        self.ui.btnReward:setEnabled(false)
    end
end

function MailBattleBossReward:createReward()
    local rewardId = self.mailInfo:getProperty("rewardId")
    if string.isNilOrEmpty(rewardId) ~= false then
        return
    end
    local rewardList = string.split(rewardId, "|")
    local cellW = 120
    local iconSize = 94
    local iconBgSize = 90
    local viewSize = self.ui.m_nodeList:getContentSize()

    self.ui.m_nodeList:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setViewSize(viewSize)
    scrollView:setAnchorPoint(cc.p(0, 0))
    scrollView:setPosition(cc.p(0, 0))

    local validCount = 0
    for k,v in ipairs(rewardList or {}) do
        if string.isNilOrEmpty(v) == false then
            local rewardDetail = string.split(v, ",")
            local type
            local itemId
            local num
            if #rewardDetail >= 3 then
                type = RewardController:call("getTypeByName", tostring(rewardDetail[1]))
                itemId = rewardDetail[2]
                if rewardDetail[1] == "goods" then
                    type = getRewardType(itemId)
                end
                num = rewardDetail[3]
            end
            local value = {
                id = itemId,
                num = num
            }
            local info = {
                value = value,
                type = "7"
            }
            local cell = cc.Layer:create()
            Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
            LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
            cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
            cell:setScale(0.8)

            validCount = validCount + 1
            cell:setPositionX(cellW * (validCount - 1))
            cell:setPositionY(-8)
            scrollView:addChild(cell)
        end
    end

    local totalWidth = validCount * cellW
    scrollView:setContentSize(cc.size(totalWidth, viewSize.height))
    -- 奖励不足一行时居中显示，禁用滑动
    if totalWidth < viewSize.width then
        scrollView:setPositionX((viewSize.width - totalWidth) / 2)
        scrollView:setTouchEnabled(false)
    end
    self.ui.m_nodeList:addChild(scrollView)
end

function MailBattleBossReward:onGetReward(param)
    self.isGetReward = true
    MailController:call("getInstance"):call("mailGetReward", self.mailInfo:getProperty("uid"), self.mailInfo:getProperty("type"))
end

function MailBattleBossReward:createTableView()
    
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

function MailBattleBossReward:cellSizeForTable(tab, idx)
    return 534,125
end

function MailBattleBossReward:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = MailBattleBossReportRankCell.new()
    end

    cell:refreshCell(self.m_rankData[idx],idx)
  
    return cell
end

function MailBattleBossReward:cellsInRewardsTableView(tab, idx)
    local count =  #self.m_rankData 
    return count
end


function MailBattleBossReward:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
end

function MailBattleBossReward:onExit()
    unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
end



-- 点击删除邮件
function MailBattleBossReward:onClickBtnDelete()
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



function MailBattleBossReward:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailBattleBossReward:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailBattleBossReward:onClickBtnRight()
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

return MailBattleBossReward
