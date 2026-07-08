-- 世界boss界面
local WorldBossResultMailView = class("WorldBossResultMailView", function() return PopupBaseView:create() end)

function WorldBossResultMailView.create(mailInfo)
    local view = WorldBossResultMailView.new()
    Drequire("game.Mail.WorldBossResultMailView_ui"):create(view, 5)
    if view:initView(mailInfo) then
        return view
    end
end
 
function WorldBossResultMailView:initView(mailInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    if mailInfo == nil then
        return false
    end
    self.m_mailInfo = mailInfo
    self.isGetReward = false
    registerTouchHandler(self)

    self:setIsHDPanel(true)
    self:setMailInfo(mailInfo)

    -- 加载资源
    CCLoadSprite:doResourceByCommonIndex(7, true)
    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(205, true)
    CCLoadSprite:doResourceByCommonIndex(204, true)
    CCLoadSprite:doResourceByCommonIndex(6, true)

    -- 初始化UI元素
    local extH = self:getExtendHeight()
    self.ui.m_contentContainer:setContentSize(CCSize(
        self.ui.m_contentContainer:getContentSize().width,
        self.ui.m_contentContainer:getContentSize().height + extH
    ))
    self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY() - extH)
    self.ui.m_bgNode:setPositionY(self.ui.m_bgNode:getPositionY() - extH)
    CCCommonUtilsForLua:call("makeBG", self.ui.m_bgNode, getWinSize(), "Mail_diban.png")

    -- 判断是否胜利
    self.m_isWin = true
    local saveDict = self.m_info.saveDict
    if saveDict and saveDict:objectForKey("isWin") then
        local isWin = saveDict:objectForKey("isWin"):intValue()
        self.m_isWin = (isWin == 1)
    end
    local titleText = self.m_isWin and _lang("52630092") or _lang("52630093")
    self.ui.m_mailTitle:setString(titleText)
    self.ui.m_rewardTitleText:setString(_lang("102139"))
    self.ui.m_totalNode:removeChild(self.ui.m_rewardNode)

    self:setTitleInfo()

    -- 设置时间
    local createTime = self.m_info.createTime
    local time = CCCommonUtilsForLua:call("timeStampToDate", createTime/1000)
    self.ui.m_timeText:setString(time)

    -- 创建滚动视图
    local w = self.ui.m_contentContainer:getContentSize().width
    local h = self.ui.m_contentContainer:getContentSize().height
    self.m_scroll = CCScrollView:create(CCSize(w, h))
    self.m_scroll:setAnchorPoint(ccp(0, 1))
    self.m_scroll:setTouchPriority(1)
    self.m_scroll:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_contentContainer:addChild(self.m_scroll)

    self.m_ListNode = CCNode:create()
    self.m_scroll:addChild(self.m_ListNode)

    -- 加载邮件内容
    local isReadContent = self.m_info.isReadContent
    local uid = self.m_info.uid
    local type = self.m_info.type
    if not isReadContent then
        MailController:getInstance():readMailFromServer(uid, tostring(type))
        GameController:getInstance():showWaitInterface()
    else
        self:refreshContent(nil)
    end

    -- 设置战斗图片
    local battlePic = CCLoadSprite:createSprite("worldBossMail.png")
    self.ui.m_battlePicNode:removeAllChildren()
    self.ui.m_battlePicNode:addChild(battlePic)

    self.ui.m_addSaveBtn:setVisible(false)
    self.ui.m_deleteBtn:setPositionX(0)

    return true
end

function WorldBossResultMailView:setMailInfo(mailInfo)
    self.m_info = {
        saveDict = mailInfo:getProperty("saveDict"),
        createTime = mailInfo:getProperty("createTime"),
        isReadContent = mailInfo:getProperty("isReadContent"),
        type = mailInfo:getProperty("type"),
        uid = mailInfo:getProperty("uid"),
        fromUid = mailInfo:getProperty("fromUid"),
        title = mailInfo:getProperty("title"),
        contents = mailInfo:getProperty("contents"),
        rewardId = mailInfo:getProperty("rewardId"),
        rewardStatus = mailInfo:getProperty("rewardStatus"),
        save = mailInfo:getProperty("save"),
        isShare = mailInfo:getProperty("isShare"),
        fromName = mailInfo:getProperty("fromName"),
        }
    if mailInfo:getProperty("leaderCount") then
        self.m_info.leaderCount = mailInfo:getProperty("leaderCount")
    end
    if mailInfo:getProperty("memberCount") then
        self.m_info.memberCount = mailInfo:getProperty("memberCount")
    end
    -- 发起者每日特殊奖励限制次数
    self.specialReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k2") or 0
    -- 参与者每日奖励限制次数
    self.basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k3") or 0
end

function WorldBossResultMailView:setTitleInfo()
    self.def_mLevel = ""
    self.nameStr = ""
    self.ui.m_titleText:setString(self.m_info.title)
    
    if not self.m_info.saveDict then
        return
    end
    
    local defDict = self.m_info.saveDict:objectForKey("def")
    if defDict then
        local def_id = defDict:valueForKey("id"):intValue()
        local def_mLevel = defDict:valueForKey("mLevel"):intValue()
        local nameStr = CCCommonUtilsForLua:call("getNameById", tostring(def_id))
        self.ui.m_titleText:setString(_lang_2("53142825", tostring(def_mLevel), nameStr))
        self.def_mLevel = def_mLevel
        self.nameStr = nameStr
        self.m_monsterId = tostring(def_id)
    end
end

function WorldBossResultMailView:refreshGetBack()
    self.m_info.rewardStatus = 1 -- 已领取
    local count = #self.cellArr or 0
    for i = 1, count do
        local cell = self.cellArr[i]
        cell:refreshCover(true)
    end
end

function WorldBossResultMailView:refreshContent(p)
    local txtW = 580
    if self.m_info.type == MailType.MAIL_FRESHER or self.m_info.type == MailType.MAIL_DIGONG then
        self.ui.m_contentContainer:setContentSize(CCSizeMake(380, self.ui.m_contentContainer:getContentSize().height - 30))
        self.ui.m_contentContainer:setPosition(ccp(-90, self.ui.m_contentContainer:getPositionY() + 80))
        txtW = 380
    end
    
    self.m_totalH = 0
    local tempstr = self.m_info.contents
    
    self.m_ListNode:removeAllChildren()
    self.ui.m_infoNode:removeAllChildren()

    self.ui.m_failedTitleText:setString("")
    if not self.m_isWin then
        self.ui.m_failedTitleText:setString(getLang("53142867",self.def_mLevel,self.nameStr)) -- 战斗失败显示
        return
    end

    local tempstr = getLang("137453")
    local belong = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "belong") -- 活动怪 没有特殊奖励
    if belong == "1" then
        self.basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k7") or 0
    end

    if self.m_info.leaderCount >= 0 then -- 发起者
        local num = tonumber(self.specialReward) - self.m_info.leaderCount
       
        if num >= 0 and belong ~= "1" then
            tempstr = getLang("53142854", self.def_mLevel, self.nameStr, num) -- 发起者还有特殊奖励次数
        else
            tempstr = getLang("53142844", self.def_mLevel, self.nameStr) 
        end
    elseif self.m_info.memberCount >= 0 then -- 成员
        local count = tonumber(self.basicReward) - self.m_info.memberCount
        if count >= 0 then
            tempstr = getLang("53142845", self.def_mLevel, self.nameStr, count)
        else
            tempstr = getLang("53142846", 0)
        end 
    else
        tempstr = getLang("137452")
    end
    showStr = "<s 22><c 939393ff><h " .. tempstr .. "@1>"
    
    if self.m_info.type == MailType.MAIL_ALLIANCEAPPLY then
        showStr = ""
    end
    local richLabelH = 0
    richLabel = IFHyperlinkText:call("create", showStr, CCSize(txtW - 30, 0), false, false)
    
    if richLabel then
        self.ui.m_infoNode:addChild(richLabel)
        richLabel:setAnchorPoint(ccp(0, 1))
        local contentWidth = txtW - 30
        richLabel:setPosition(ccp(-contentWidth / 2, -5))
        local function onRegisterHyper() self:onLinkClicked() end
        local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
        richLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
        richLabel:setColor(self.ui.m_titleText:getColor())
        richLabelH = richLabel:getContentSize().height
    end
    
    self:refrehsReward(richLabelH)
    self:setAllBtnPosition()
    -- self:showShareBtn()
    
    self.m_ListNode:setPositionY(-self.m_totalH)
    self.m_scroll:setContentSize(CCSize(self.ui.m_contentContainer:getContentSize().width, -self.m_totalH))
    self.m_scroll:setContentOffset(ccp(0, self.ui.m_contentContainer:getContentSize().height - (-self.m_totalH)))
end

function WorldBossResultMailView:refrehsReward(richLabelH)
    local w = self.ui.m_contentContainer:getContentSize().width
    
    if self.m_info.rewardId == "" and not self.m_isWin then
        return -- 战斗失败并且没有奖励，不显示奖励节点
    end
    
    self.m_ListNode:addChild(self.ui.m_rewardNode)
    
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_rewardNode:setPosition(768, self.m_totalH)
    else
        self.ui.m_rewardNode:setPosition(320, self.m_totalH)
    end
    
    if self.m_info.rewardId == "" and self.m_isWin then
        return -- 战斗胜利并且奖励次数为0，只显示一句多语言
    end
    
    local vector = splitString(self.m_info.rewardId, "|")
    
    local count = #vector
    local ceHG = 110
    local lineCnt = math.floor((count - 1) / 5) + 1 -- 行数
    
    self.ui.m_listBG:setContentSize(CCSize(self.ui.m_listBG:getContentSize().width,120 + richLabelH + lineCnt * ceHG + 50))
    self.m_totalH = self.m_totalH - self.ui.m_listBG:getContentSize().height
    local startY = self.ui.m_rewardNode:getPositionY() - richLabelH - 105
    
    local startX = 100
    local cellSpacing = 110
    self.cellArr = {}
    for i = 1, count do
        local itemData = vector[i]
        local cell = Drequire("game.Mail.WorldBossResultMailCell"):create()
        if not cell then
            break
        end
        cell:refreshCell(vector[i], self.m_info.rewardStatus == 1)
        self.m_ListNode:addChild(cell);
        local row = math.floor((i - 1) / 5) -- 计算行号
        local col = (i - 1) % 5 -- 计算列号
        local cellX = startX + cellSpacing * col
        local cellY = startY - row * ceHG
        cell:setPosition(cellX, cellY)
        self.cellArr[i] = cell
    end

end

function WorldBossResultMailView:setAllBtnPosition()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, _lang("105572"))
    self.ui.m_rewardBtn:setVisible(false)

    self.m_totalH = self.m_totalH - 10
    local count = 0
    local wh = self.ui.m_contentContainer:getContentSize().width

    -- 收取奖励按钮
    if self.m_info.rewardId ~= "" then
        -- self.m_ListNode:addChild(self.ui.m_rewardBtn)
        local btnFixY = self.m_totalH + 100
        self.ui.m_rewardBtn:setPosition(0, btnFixY - 32)

        if self.m_info.rewardStatus == 0 then
            -- 可领取状态
        else
            self.ui.m_rewardBtn:setEnabled(false)
        end
        
        self.ui.m_rewardBtn:setVisible(true)
        count = count + 1
    end

    if count > 0 then
        self.m_totalH = self.m_totalH - 64
    end

    -- 设置收藏按钮状态
    if self.m_info.save == 0 then
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(
            CCLoadSprite:call("createScale9Sprite", "Mail_unlock.png"),CCControlStateNormal)
    else
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(
            CCLoadSprite:call("createScale9Sprite", "Mail_lock.png"),CCControlStateNormal)
    end

    if self.m_info.type == MailType.MAIL_SELF_SEND or self.m_info.type == MailType.MAIL_MOD_PERSONAL then
        self.ui.m_addSaveBtn:setVisible(false)
    end

end
function WorldBossResultMailView:onEnter()
    -- registerScriptObserver(self, self.refreshContent, "mailContentRead")
    registerScriptObserver(self, self.refreshGetBack, "mailGetRewardRefresh")
    self:setTouchEnabled(true)
end

function WorldBossResultMailView:onExit()
    -- unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
    self:setTouchEnabled(false);
end

function WorldBossResultMailView:onClickBtnReward()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    self.ui.m_rewardBtn:setEnabled(false)
    MailController:call("mailGetReward", self.m_info.uid, self.m_info.type)
end

function WorldBossResultMailView:onLinkClicked(ccObj)
    if self.m_linkURL == nil or string.len(self.m_linkURL) == 0 then
        return
    end
    GameController:call("goTurntoUrl", self.m_linkURL)
end

-- 点击删除邮件
function WorldBossResultMailView:onDeleteClick()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    if self.m_info.rewardStatus == 0 and string.isNilOrEmpty(self.m_info.rewardId) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.m_info.save ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end

    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.m_info.uid, tostring(self.m_info.type))
        PopupViewController:call("goBackPopupView")
    end ), false)
end

function WorldBossResultMailView:onAddSaveClick()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    if self.m_mailInfo:getProperty("save") == 1 then       
        MailController:call("cancelSaveMailFromServer", self.m_mailInfo:getProperty("uid"), self.m_mailInfo:getProperty("type"))
        self.m_mailInfo:setProperty("save",0)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105576")) 
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_unlock.png"), CCControlStateNormal) 
    else
        if MailController:call("isMailFull", 2) then --SAVEMAIL
            CCCommonUtilsForLua:call("flyText", "full")
            return
        end  
        MailController:call("saveMailFromServer", self.m_mailInfo:getProperty("uid"),self.m_mailInfo:getProperty("type"))
        self.m_mailInfo:setProperty("save",1)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105575"))  
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_lock.png"), CCControlStateNormal)
    end
end

function WorldBossResultMailView:onClickBtnDrawCode()
    CCDeviceForLua:call("clipboardSetText", self.m_mailInfo:getProperty("drawCode"))
    LuaController:flyHint("", "", getLang("105078"))    --105078=复制完成
end

function WorldBossResultMailView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

return WorldBossResultMailView