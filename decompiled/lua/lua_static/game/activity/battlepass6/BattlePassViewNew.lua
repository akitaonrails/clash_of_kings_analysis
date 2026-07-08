local BattlePassViewNew = class("BattlePassView", PopupBaseView)
local BattlePassViewNewCell = class("BattlePassViewNewCell", cc.Layer)

function BattlePassViewNewCell:ctor(reqRewardCB, reqUnlockCB)
    CCLoadSprite:call("loadDynamicResourceByName", "57753_face")
    Drequire("game.activity.battlepass6.BattlePassViewNewCell_ui"):create(self, 0)
    self.reqRewardCB = reqRewardCB
    self.reqUnlockCB = reqUnlockCB
end

function BattlePassViewNewCell:onEnter()
    gNotifierCenter:listen("level_up_anim_progress", self.playLevelUpAnim, self)
    gNotifierCenter:listen("BattlePassControllerNew_vip_changed", self.refreshUnlockState, self)
    gNotifierCenter:listen("get_reward_success", self.refreshAlreadyGetState, self)
    registerScriptObserver(self, self.refreshUnlockState, PAYMENT_COMMAND_RETURN)
end

function BattlePassViewNewCell:onExit()
    gNotifierCenter:ignore("level_up_anim_progress", self.playLevelUpAnim, self)
    gNotifierCenter:ignore("BattlePassControllerNew_vip_changed", self.refreshUnlockState, self)
    gNotifierCenter:ignore("get_reward_success", self.refreshAlreadyGetState, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function BattlePassViewNewCell:onOrdinaryClicked()
    self:onReqGetReward(0)
end

function BattlePassViewNewCell:onEliteClicked()
    self:onReqGetReward(1)
end

function BattlePassViewNewCell:onKing1Clicked()
    self:onReqGetReward(2)
end

function BattlePassViewNewCell:onKing2Clicked()
    self:onReqGetReward(2)
end

function BattlePassViewNewCell:onReqGetReward(rewardType)
    if self.reqRewardCB then
        self.reqRewardCB(self.level, rewardType)
    end
end

function BattlePassViewNewCell:onUnlockEliteClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:onReqUnlockReward(0)
end

function BattlePassViewNewCell:onUnlockKing1Clicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:onReqUnlockReward(1)
end

function BattlePassViewNewCell:onUnlockKing2Clicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:onReqUnlockReward(1)
end

function BattlePassViewNewCell:onReqUnlockReward(rewardType)
    if self.reqUnlockCB then
        self.reqUnlockCB(self.level, rewardType)
    end
end

function BattlePassViewNewCell:playLevelUpAnim(data)
    if self.level == data.level - 1 then
        self:refreshLevelLight(false)
        self.ui.m_pVerticalProgress:setScaleY(data.progress * 1.45)
    elseif self.level == data.level then
        if data.progress > 0.9 then
            self:refreshLevelLight(true)
        end
    end
end

function BattlePassViewNewCell:refreshCell(index, rewardData)
    self.level = index
    local controller = BattlePassControllerNew.getInstance()

    if index <= controller.maxLevel then
        self.ui.m_pLevelLabel:setString(tostring(index))
        self.ui.m_pPointLabel:setString(tostring(rewardData.totalPoints))
    else
        local times = math.max(controller.level - controller.maxLevel, 0)
        self.ui.m_pLevelLabel:setString(string.format("X%d", times))
        self.ui.m_pPointLabel:setString(tostring(rewardData.points))
    end

    if index <= controller.level then
        self.ui.m_pLevelBGSp:setSpriteFrame("shilian_dengji_di2.png")
    else
        self.ui.m_pLevelBGSp:setSpriteFrame("shilian_dengji_di.png")
    end

    self.ui.m_pOrdinaryNode:removeAllChildren()
    self.ui.m_pEliteNode:removeAllChildren()
    self.ui.m_pKingNode1:removeAllChildren()
    self.ui.m_pKingNode2:removeAllChildren()

    self:refreshOrdinaryReward(rewardData.freeReward[1])
    self:refreshEliteReward(rewardData.payReward[1])
    self:refreshKingReward(rewardData.superPayReward)
    self:refreshVerticalProgress()
end

function BattlePassViewNewCell:refreshOrdinaryReward(rewardData)
    local itemData = {}
    itemData.type = rewardData.type
    itemData.itemId = rewardData.value.id
    itemData.num = rewardData.value.num
    itemData.txtBg = true
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pOrdinaryNode, 80, nil, nil, nil, true)
    self.ui.m_pOrdinaryNumLabel:setString(tostring(itemData.num))

    local controller = BattlePassControllerNew.getInstance()
    self.ui.m_pOrdinaryYes:setVisible(controller:isFreeRewardAlreadyGet(self.level))
end

function BattlePassViewNewCell:refreshEliteReward(rewardData)
    local itemData = {}
    itemData.type = rewardData.type
    itemData.itemId = rewardData.value.id
    itemData.num = rewardData.value.num
    itemData.txtBg = true
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pEliteNode, 80, nil, nil, nil, true)
    self.ui.m_pEliteNumLabel:setString(tostring(itemData.num))

    CCCommonUtilsForLua:setSpriteGray(self.ui.m_pEliteFrame, true)

    local controller = BattlePassControllerNew.getInstance()
    self:refreshUnlockState()
    self:refreshCanGetRewardState()
    self.ui.m_pEliteYes:setVisible(controller:isPayRewardAlreadyGet(self.level))
end

function BattlePassViewNewCell:refreshKingReward(rewardData)
    self.ui.m_pKingPNode1:setVisible(false)
    self.ui.m_pKingPNode2:setVisible(false)
    if rewardData[1] then
        self.ui.m_pKingPNode1:setVisible(true)
        local data = rewardData[1]
        local itemData = {}
        itemData.type = data.type
        itemData.itemId = data.value.id
        itemData.num = data.value.num
        itemData.txtBg = true
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pKingNode1, 80, nil, nil, nil, true)
        self.ui.m_pKingLabel1:setString(tostring(itemData.num))
    end

    if rewardData[2] then
        self.ui.m_pKingPNode2:setVisible(true)
        local data = rewardData[2]
        local itemData = {}
        itemData.type = data.type
        itemData.itemId = data.value.id
        itemData.num = data.value.num
        itemData.txtBg = true
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pKingNode2, 80, nil, nil, nil, true)
        self.ui.m_pKingLabel2:setString(tostring(itemData.num))
    end

    local controller = BattlePassControllerNew.getInstance()
    self:refreshUnlockState()

    self.ui.m_pKingYes1:setVisible(controller:isSuperPayRewardAlreadyGet(self.level))
    self.ui.m_pKingYes2:setVisible(controller:isSuperPayRewardAlreadyGet(self.level))
end

function BattlePassViewNewCell:refreshUnlockState()
    local controller = BattlePassControllerNew.getInstance()
    self.ui.m_pEliteLock:setVisible(not controller.isVipUnlock)
    self.ui.m_pKingLock1:setVisible(not controller.isSuperVipUnlock)
    self.ui.m_pKingLock2:setVisible(not controller.isSuperVipUnlock)

    self:refreshCanGetRewardState()
end

function BattlePassViewNewCell:refreshAlreadyGetState()
    local controller = BattlePassControllerNew.getInstance()
    self.ui.m_pOrdinaryYes:setVisible(controller:isFreeRewardAlreadyGet(self.level))
    self.ui.m_pEliteYes:setVisible(controller:isPayRewardAlreadyGet(self.level))
    self.ui.m_pKingYes1:setVisible(controller:isSuperPayRewardAlreadyGet(self.level))
    self.ui.m_pKingYes2:setVisible(controller:isSuperPayRewardAlreadyGet(self.level))

    self:refreshCanGetRewardState()
end

function BattlePassViewNewCell:refreshCanGetRewardState()
    self:refreshOrdinaryFrame()
    self:refreshEliteFrame()
    self:refreshKingFrames()
end

function BattlePassViewNewCell:refreshOrdinaryFrame()
    local controller = BattlePassControllerNew.getInstance()
    local visible = (self.level <= controller.level) and (not controller:isFreeRewardAlreadyGet(self.level))

    if visible then
        if not self.ordinaryFrame then
            local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
            local json = _rootPath.."dresource/lingzhu_bp_kang1.json"
            local atlas = _rootPath.."dresource/sk_57753_kuang1_Spine.atlas"
            self.ordinaryFrame = IFSkeletonAnimation:call("create", json, atlas)
            self.ordinaryFrame:setAnimation(0, "animation", true)
            self.ordinaryFrame:setScale(1.3)
            self.ui.m_pOrdinaryFrameNode:addChild(self.ordinaryFrame)
        end
        self.ordinaryFrame:setVisible(true)
    else
        if self.ordinaryFrame then
            self.ordinaryFrame:setVisible(false)
        end
    end
end

function BattlePassViewNewCell:refreshEliteFrame()
    local controller = BattlePassControllerNew.getInstance()
    local visible = (self.level <= controller.level) and (not controller:isPayRewardAlreadyGet(self.level)) and controller.isVipUnlock

    if visible then
        if not self.eliteFrame then
            local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
            local json = _rootPath.."dresource/lingzhu_bp_kang2.json"
            local atlas = _rootPath.."dresource/sk_57753_kuang2_Spine.atlas"
            self.eliteFrame = IFSkeletonAnimation:call("create", json, atlas)
            self.eliteFrame:setAnimation(0, "animation", true)
            self.eliteFrame:setScale(1.3)
            self.ui.m_pEliteFrameNode:addChild(self.eliteFrame)
        end
        self.eliteFrame:setVisible(true)
    else
        if self.eliteFrame then
            self.eliteFrame:setVisible(false)
        end
    end
end

function BattlePassViewNewCell:refreshKingFrames()
    self:refreshKingFrame1()
    self:refreshKingFrame2()
end

function BattlePassViewNewCell:refreshKingFrame1()
    local controller = BattlePassControllerNew.getInstance()
    local visible = (self.level <= controller.level) and (not controller:isSuperPayRewardAlreadyGet(self.level)) and controller.isSuperVipUnlock

    if visible then
        if not self.kingFrame1 then
            local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
            local json = _rootPath.."dresource/lingzhu_bp_kang3.json"
            local atlas = _rootPath.."dresource/sk_57753_kuang3_Spine.atlas"
            self.kingFrame1 = IFSkeletonAnimation:call("create", json, atlas)
            self.kingFrame1:setAnimation(0, "animation", true)
            self.kingFrame1:setScale(1.3)
            self.ui.m_pKingFrameNode1:addChild(self.kingFrame1)
        end
        self.kingFrame1:setVisible(true)
    else
        if self.kingFrame1 then
            self.kingFrame1:setVisible(false)
        end
    end
end

function BattlePassViewNewCell:refreshKingFrame2()
    local controller = BattlePassControllerNew.getInstance()
    local visible = (self.level <= controller.level) and (not controller:isSuperPayRewardAlreadyGet(self.level)) and controller.isSuperVipUnlock

    if visible then
        if not self.kingFrame2 then
            local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
            local json = _rootPath.."dresource/lingzhu_bp_kang3.json"
            local atlas = _rootPath.."dresource/sk_57753_kuang3_Spine.atlas"
            self.kingFrame2 = IFSkeletonAnimation:call("create", json, atlas)
            self.kingFrame2:setAnimation(0, "animation", true)
            self.kingFrame2:setScale(1.3)
            self.ui.m_pKingFrameNode2:addChild(self.kingFrame2)
        end
        self.kingFrame2:setVisible(true)
    else
        if self.kingFrame2 then
            self.kingFrame2:setVisible(false)
        end
    end
end

function BattlePassViewNewCell:refreshLevelLight(show)
    if show then
        if not self.light then
            local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
            local json = _rootPath.."dresource/lingzhushilian_bp_deng.json"
            local atlas = _rootPath.."dresource/sk_57753_Spine.atlas"
            local light = IFSkeletonAnimation:call("create", json, atlas)
            light:setAnimation(0, "animation", true)
            self.ui.m_pLevelPNode:addChild(light)
            self.light = light
        end
        self.light:setVisible(true)
    else
        if self.light then
            self.light:setVisible(false)
        end
    end
end

function BattlePassViewNewCell:refreshVerticalProgress()
    local controller = BattlePassControllerNew.getInstance()
    if self.level < controller.level then
        self.ui.m_pVerticalProgress:setScaleY(1.45)
    end
    if self.level == 1 then
        self.ui.m_pUpperLineGray:setVisible(true)
        self.ui.m_pUpperLineLight:setVisible(self.level < controller.level)
    else
        self.ui.m_pUpperLine:setVisible(false)
    end
    
    self.ui.m_pLowerLine:setVisible(self.level <= controller.maxLevel)
    self:refreshLevelLight(self.level == controller.level)
end

---------------------------------------------------------------------------------

function BattlePassViewNew:create()
    local node = BattlePassViewNew.new()
    Drequire("game.activity.battlepass6.BattlePassViewNew_ui"):create(node, 0)
    node:initNode()
    return node
end

function BattlePassViewNew:initNode()
    self.controller = BattlePassControllerNew.getInstance()

    self.ui.m_pLevelUpProgress = tolua.cast(self.ui.m_pLevelUpProgress, "cc.ProgressTimer")
    self:playExpAndLevelAnim()

    self:initChestAnim()
    self:refreshTableView()
    self:startCountDown()
    self:refreshChestInfo()
end

function BattlePassViewNew:initChestAnim()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/xiaobaoxianghuangdong.json"
    local atlas = _rootPath.."dresource/sk_57753_Spine.atlas"
    local chest = IFSkeletonAnimation:call("create", json, atlas)
    self.ui.m_pChestNode:addChild(chest)
    self.chestAni = chest
end

function BattlePassViewNew:onEnter()
    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshChestInfo, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:listen("get_reward_success", self.refreshTableView, self)
    gNotifierCenter:listen("BattlePassBoxViewNew.getBoxRwd",self.refreshChestInfo, self)
end

function BattlePassViewNew:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:ignore("get_reward_success", self.refreshTableView, self)
    gNotifierCenter:ignore("BattlePassBoxViewNew.getBoxRwd",self.refreshChestInfo, self)
end

function BattlePassViewNew:onPaySuccess()
    self:refreshChestInfo()
    self:refreshTableView()
end

function BattlePassViewNew:refreshChestInfo()
    local chestCount = self.controller:getChestCount()
    local keyCount = self.controller:getKeyInfo()
    self.ui.m_pChestCountLabel:setString(tostring(chestCount))

    local visible = chestCount > 0 and keyCount > 0
    self.ui.m_pChestRedDot:setVisible(visible)
    if visible then
        self.chestAni:setAnimation(0, "animation", true)
    else
        self.chestAni:clearTrack(0)
    end
end

function BattlePassViewNew:startCountDown()
    local obj = ActivityController:call("getActObj", "57753")
    local startTime = obj:getProperty("startTime")
    local endTime = obj:getProperty("endTime")
    local now = tonumber(GlobalData:call("getWorldTime")) 
    if now < endTime then
        self.updateNode = cc.Node:create()
        self:addChild(self.updateNode)
        scheduleUpdate(self.updateNode, function(what, dt)
            local curTime = tonumber(GlobalData:call("getWorldTime"))
            self.ui.m_pCountDownLabel:setString(format_time(endTime - curTime))
        end)
    end
end

function BattlePassViewNew:onClickBtnBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

-- 点击信息
function BattlePassViewNew:onClickBtnInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local params = {}
    local desc_tips = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57753", "desc_tips")  
    params.title = getLang("108730")	--108730=说明
    params.info = getLang(desc_tips)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BattlePassViewNew:onAddExpClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.firstViewKey = "integrateDailyActive2025"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
    self:call("closeSelf")
end

function BattlePassViewNew:onRewardPreviewClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.battlepass6.BattlePassPreViewNew").create()
    PopupViewController:addPopupView(view)
end

function BattlePassViewNew:onAdvancedTrialClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.controller:reqGetAllReward()
end

function BattlePassViewNew:playExpAndLevelAnim()
    self.updateNode = cc.Node:create()
    self:addChild(self.updateNode)
    self.ui.m_pLevelLabel:setString(string.format("Lv.%d", math.min(self.controller.level, self.controller.maxLevel)))
    local deltaTime = 0.5
    if self.controller.normalRewardData[self.controller.level+1] then
        local levelUpExp = self.controller.normalRewardData[self.controller.level+1].points
        local exp = self.controller.exp
        local oldExp = self.controller.oldExp or exp
        oldExp = exp < oldExp and exp or oldExp
        local percentage = exp * 100/levelUpExp
        local oldPercentage = oldExp * 100/levelUpExp
        
        scheduleForTime(self.updateNode, function(_time)
            local lerp = _time/deltaTime
            self.ui.m_pProgressLabel:setString(string.format("%d/%d", lerpForScalar(oldExp, exp, lerp), levelUpExp))
            self.ui.m_pLevelUpProgress:setPercentage(lerpForScalar(oldPercentage, percentage, lerp))
            if self.controller.oldLevel and self.controller.level ~= self.controller.oldLevel then
                gNotifierCenter:trigger("level_up_anim_progress", {level=self.controller.level, progress=lerp})
            end
        end,
        function()
            self.ui.m_pProgressLabel:setString(string.format("%d/%d", exp, levelUpExp))
            self.ui.m_pLevelUpProgress:setPercentage(percentage)
        end,
        deltaTime)
    else
        -- 最大等级
        self.ui.m_pProgressLabel:setString(getLang("52666031"))
        self.ui.m_pLevelUpProgress:setPercentage(100)
    end

    if self.controller.oldLevel and self.controller.level ~= self.controller.oldLevel then
        local function normalizedScale(lerp)
            local p = math.pow(lerp, 0.5)
            return p * (1 - p)
        end

        scheduleForTime(self.updateNode, function(_time)
            local lerp = _time/deltaTime
            self.ui.m_pLevelLabel:setScale(normalizedScale(lerp)*4 + 1)
        end,
        function()
            self.ui.m_pLevelLabel:setScale(1)
        end,
        deltaTime)
    end
end

function BattlePassViewNew:refreshTableView()
    local ws2 = self.ui.m_pAdvancedTrialBtn:convertToWorldSpace(ccp(0,0))
    if not self.top then
        local ws1 = self.ui.m_pTitle3:convertToWorldSpace(ccp(0,0))
        self.top = ws1.y - 30
    end
    local top = self.top

    local bottom = 0
    if self.controller:hasNotReceivedReward() then
        bottom = ws2.y + 110
        self.ui.m_pBottomNode:setVisible(true)
    else
        bottom = 0
        self.ui.m_pBottomNode:setVisible(false)
    end

    local size = cc.Director:getInstance():getVisibleSize()
    self.ui.m_pContentNode:setPositionY((top+bottom)/2)
    self.ui.m_pContentNode:setContentSize(cc.size(size.width, top-bottom))

    if self.rewardTableView then
        self.rewardTableView:removeFromParent()
    end
    local tableView = cc.TableView:create(cc.size(size.width,top-bottom))
    self.ui.m_pContentNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()

    self.rewardTableView = tableView
    self:scrollTableViewToCurrLevel()
end

function BattlePassViewNew:scrollTableViewToCurrLevel()
    local cellSizeW, cellSizeH = self:cellSizeForTable()
    local contentSize = self.ui.m_pContentNode:getContentSize()
    local count = self:numberOfCellsInTableView()
    local totalHeight = count * cellSizeH

    local targetLevel = math.max(math.min(count, self.controller.level),1)
    local scrolledItemCount = count - targetLevel
    local scrolledHeight = scrolledItemCount * cellSizeH - (contentSize.height - cellSizeH)
    scrolledHeight = math.max(0, scrolledHeight)
    self.rewardTableView:setContentOffset(ccp(0, -scrolledHeight))
end

function BattlePassViewNew:cellSizeForTable(tab, idx)
    return 640, 150
end

function BattlePassViewNew:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = nil
    if not cell then
        cell = BattlePassViewNewCell.new(function(level, rewardType)
            self:onReqGetReward(level, rewardType)
        end,
        function(level, rewardType)
            self:onReqUnlockReward(level, rewardType)
        end)
    end
    local rewardConfig = self.controller.normalRewardData[idx] or self.controller.repeatRewardData
    cell:refreshCell(idx, rewardConfig)
    return cell
end

function BattlePassViewNew:numberOfCellsInTableView(tab, idx)
    return #self.controller.normalRewardData + 1
end

function BattlePassViewNew:isRewardUnlocked(level, rewardType)
    if rewardType == 0 then -- 付费奖励
        return self.controller.isVipUnlock
    elseif rewardType == 1 then -- 超级付费奖励
        return self.controller.isSuperVipUnlock
    else
        return true
    end
end

function BattlePassViewNew:onReqGetReward(level, rewardType)
    self.controller:reqGetAllReward()
end

function BattlePassViewNew:onReqUnlockReward(level, rewardType)
    -- if self:isRewardUnlocked(level, rewardType) then
    --     print(level, rewardType, "already unlock")
    --     return
    -- end
    -- print("require unlock reward, level=",level,", type=",rewardType)
    local view = Drequire("game.activity.battlepass6.BattlePassPayViewNew").create()
    PopupViewController:addPopupView(view)
end

function BattlePassViewNew:onOpenChestClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.battlepass6.BattlePassChestNew").create()
    PopupViewController:addPopupView(view)
end

return BattlePassViewNew