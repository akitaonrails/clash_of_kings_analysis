-- 里程碑Cell

local GreenMileStoneCell = class("GreenMileStoneCell",function() return CCTableViewCell:new() end)
local GreenMileStoneController = require("game.GreenMileStone.GreenMileStoneController").getInstance()

local TASKSTATE = {
    UnFinish = -1, -- 未完成结束
    Doing = 0, -- 进行中
    Complete = 1, -- 可领奖
    Reveived = 2, -- 已领取
    UnOpen = 3 -- 未开启
}

local TASKTYPE = {
    Personal = 1, -- 个人任务
    Country = 2, -- 王国任务
    Alliance = 3 -- 联盟任务
}

function GreenMileStoneCell:create()
    CCLoadSprite:call("loadDynamicResourceByName", "monsterLayer")

    local cell = GreenMileStoneCell.new()
    Drequire("game.GreenMileStone.GreenMileStoneCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell
end

function GreenMileStoneCell:onEnter()
     local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    if self.m_needRefresh then
        self:refreshCell()   
    end 
end

function GreenMileStoneCell:onExit()
    self:endSchedule()
    self.m_needRefresh = true
end

function GreenMileStoneCell:initView()
    return true
end

function GreenMileStoneCell:refreshCell(info, idx)
    if info then
        self.m_info = info
        self.m_state = tonumber(self.m_info.state)
    end

    self.m_xmlData = GreenMileStoneController:getXmlData(self.m_info.taskId)

    -- 背景
    local spBg = CCLoadSprite:call("getSF", self.m_xmlData.bg..".png")
    if spBg then
        self.ui.m_bg:setSpriteFrame(spBg)
    end

    -- 排行榜
    self.ui.m_rankBtn:setVisible(not string.isNilOrEmpty(self.m_xmlData.rank_jump_type))

    -- 任务名称
    local taskName = getLang(self.m_xmlData.name)
    self.ui.m_taskName:setString(taskName)
    self.ui.m_taskName:enableOutline(cc.c4b(0, 0, 0, 255), 1)
    self.ui.m_taskName:enableShadow(cc.c4b(0, 0, 0, 255), cc.size(0.9, 0), 0)

    -- 进度
    local scale = tonumber(self.m_info.process) / tonumber(self.m_info.target)
    if scale > 1 then scale = 1 end
    self.ui.m_progressBar:setScaleX(scale)

    self.ui.m_proLabel1:setString("/"..tostring(self.m_info.target))
    self.ui.m_proLabel2:setString(tostring(self.m_info.process))

    -- 任务描述
    self.ui.m_taskDes:setString(getLang(self.m_xmlData.desc))
    if self.m_xmlData.param and self.m_xmlData.param ~= "" then
        local params = string.split(self.m_xmlData.param, ";")
        self.ui.m_taskDes:setString(getLang(self.m_xmlData.desc, unpack(params)))
    else
        self.ui.m_taskDes:setString(getLang(self.m_xmlData.desc))
    end

    -- 状态
    self:updateTime() -- 必须在更新状态前执行一次 设置真实状态
    self:updateState()
    if self.m_state == TASKSTATE.UnFinish then
        self.ui.m_proLabel2:setColor(cc.c3b(255, 0, 0))
    else
        self.ui.m_proLabel2:setColor(cc.c3b(255, 255, 255))
    end

    -- 奖励
    self:updateReward()

    self:startSchedule()

    self.ui.m_tipNode:setVisible(false)
end

function GreenMileStoneCell:updateState()
    self.ui.m_finishNode:setVisible(false)
    self.ui.m_timeNode:setVisible(false)
    self.ui.m_notOpenBg:setVisible(false)
    self.ui.m_rewardLight:setVisible(false)
    self.ui.m_finishLabel:setString("")
    self.ui.m_finishTimeDes:setString("")
    self.ui.m_finishTime:setString("")
    self.ui.m_time:setString("")
    self.ui.m_notFinishLabel:setString("")
    if self.m_spine then
        self.m_spine:setVisible(false)
    end

    if self.m_state == TASKSTATE.UnFinish then
        self.ui.m_finishNode:setVisible(true)
        self.ui.m_notOpenBg:setVisible(true)
        self.ui.m_finishLabel:setString(getLang("53152844"))
        local spFinish = CCLoadSprite:call("getSF", "lichengbei_weiwancheng.png")
        if spFinish then
            self.ui.m_finishSp:setSpriteFrame(spFinish)
        end 
    elseif self.m_state == TASKSTATE.Doing then
        self.ui.m_timeNode:setVisible(true)
    elseif self.m_state == TASKSTATE.Complete then
        --self.ui.m_rewardLight:setVisible(true)
        self.ui.m_timeNode:setVisible(true)
        local atlasfile = "sk_GreenMileStone_reward.atlas"
        local jsonfile = "skinparticle/sk_GreenMileStone_reward.json"
        if not self.m_spine then
            self.m_spine = utils.createSpineAnimation(atlasfile, jsonfile)
            if self.m_spine then
                self.ui.m_spineNode:addChild(self.m_spine)
            end
        end
        if self.m_spine then
            self.m_spine:setAnimation(0, "animation", true)
            self.m_spine:setVisible(true)
        end
    elseif self.m_state == TASKSTATE.Reveived then
        local day = tonumber(self.m_xmlData.start_countdown)
        local startTime = utils.getOpenServerDaysZeroTimestamp(day)
        local cdEndTime = startTime + tonumber(self.m_xmlData.countdown) * 3600
        if getTimeStamp() > cdEndTime then
            self.ui.m_finishNode:setVisible(true)
            self.ui.m_finishLabel:setString(getLang("53152843"))
            local spFinish = CCLoadSprite:call("getSF", "lichengbei_wancheng.png")
            if spFinish then
                self.ui.m_finishSp:setSpriteFrame(spFinish)
            end 
            self.ui.m_finishTimeDes:setString(getLang("53152845"))

            local type = tonumber(self.m_xmlData.type)
            if type == TASKTYPE.Personal then
                self.ui.m_finishTimeDes:setString("")
                self.ui.m_finishTime:setString("")
            elseif type == TASKTYPE.Country then
                self.ui.m_finishTimeDes:setString(getLang("53152892"))
            elseif type == TASKTYPE.Alliance then
                self.ui.m_finishTimeDes:setString(getLang("53152845"))
            end
            if self.m_info.rewardTime and type ~= TASKTYPE.Personal then
                local timeStr = CCCommonUtilsForLua:call("timeStampToUTCDate", tonumber(self.m_info.rewardTime) / 1000)
                self.ui.m_finishTime:setString(timeStr)
            end
        else
            self.ui.m_timeNode:setVisible(true)
            self.ui.m_finishNode:setVisible(true)
            self.ui.m_finishLabel:setString(getLang("53152843"))
        end
    elseif self.m_state == TASKSTATE.UnOpen then
        self.ui.m_notFinishLabel:setString(getLang("53152878"))
        self.ui.m_progressBar:setScaleX(0)
        self.ui.m_proLabel1:setString("/"..tostring(self.m_info.target))
        self.ui.m_proLabel2:setString("0")
        self.ui.m_notOpenBg:setVisible(true)
    end
    

end

function GreenMileStoneCell:updateReward()
    self.ui.m_node1:removeAllChildren()
    self.ui.m_node2:removeAllChildren()
    self.ui.m_node3:removeAllChildren()

    local rewards = GlobalData:call("getCachedRewardData", self.m_info.rewardId)
    local rewardArr = arrayToLuaTable(rewards)
    if not rewardArr then
        return
    end
    local index = 0
    if rewardArr[1] then
        local node = self:createItemNode(rewardArr[1])
        self.ui.m_node1:addChild(node)
        index = index + 1
    end
    if rewardArr[2] then
        local node = self:createItemNode(rewardArr[2])
        self.ui.m_node2:addChild(node)
        index = index + 1
    end
    if rewardArr[3] then
        local node = self:createItemNode(rewardArr[3])
        self.ui.m_node3:addChild(node)
        index = index + 1
    end

    self.m_unlockNodes = {}

    if index < 3 then
        local unlockIcons = self.m_xmlData.unlock_reward_icon
        local unlockNames = self.m_xmlData.unlock_reward_name
        local unlockDeses = self.m_xmlData.unlock_reward_des
        if unlockIcons and unlockNames and unlockDeses then
            local arr1 = string.split(unlockIcons, "|")
            local arr2 = string.split(unlockNames, "|")
            local arr3 = string.split(unlockDeses, "|")
            local nodes = {self.ui.m_node1, self.ui.m_node2, self.ui.m_node3}
            local iconIdx = 1
            for i = index + 1, 3 do
                if iconIdx > #arr1 then
                    break
                end
                local unlockNode = Drequire("game.GreenMileStone.GreenMileStoneUnlockNode"):create()
                unlockNode:setData(arr1[iconIdx], arr2[iconIdx], arr3[iconIdx])
                nodes[i]:addChild(unlockNode)
                table.insert(self.m_unlockNodes, unlockNode)
                iconIdx = iconIdx + 1
            end
        end
    end
end

function GreenMileStoneCell:createItemNode(itemData)
    local iconCellWidth = 75
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 15, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 75, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(0.75)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)

    if self.m_state == TASKSTATE.Reveived then
        local spDuigou = CCLoadSprite:createSprite("Common666_green_yes.png")
        baseNode:addChild(spDuigou)
        spDuigou:setPosition(37.5, 37.5)
        spDuigou:setScale(1.5)
        -- local color = cc.LayerColor:create()
        -- color:setOpacity(100)
        -- color:setColor(cc.c3b(0, 0, 0))
        -- color:setContentSize(cc.size(75, 75))
        -- baseNode:addChild(color)
    end
    
    return baseNode
end

function GreenMileStoneCell:startSchedule()
    if not self.entry then
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 1, false))
    end
    self:updateTime()
end

function GreenMileStoneCell:endSchedule()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    self.ui.m_timeNode:setVisible(false)
end

function GreenMileStoneCell:updateTime(dt)
    local day = tonumber(self.m_xmlData.start_countdown)
    local startTime = utils.getOpenServerDaysZeroTimestamp(day)

    local continueTime = tonumber(self.m_xmlData.countdown) * 3600
    local endTime = startTime + continueTime
    local now = getTimeStamp()
    
    -- 特殊处理设置真实状态
    if now < startTime then -- 时间没到 没开启
        self.m_state = TASKSTATE.UnOpen 
        self:updateState()
    else
        if now > endTime then -- 超过结束时间 停止计时
            self:endSchedule()
            if self.m_state == TASKSTATE.Reveived then
                self:updateState()
            end
        else
            local leftTime = endTime - now
            self.ui.m_time:setString(CC_SECTOA(leftTime))
        end
        self.m_state = tonumber(self.m_info.state)
    end
end

function GreenMileStoneCell:onClickBtnGet()
    self.ui.m_btnGet:setEnabled(false)
    GreenMileStoneController:requestReward(self.m_info.taskId)
    SoundController:call("sharedSound"):call("playEffects", SoundName.push_harbor)
end

function GreenMileStoneCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_rewardList, x, y) then
        if self.m_state == TASKSTATE.Complete  then
            return true
        end
        if self.m_unlockNodes then
            for _, node in ipairs(self.m_unlockNodes) do
                if node.getTouchNode and isTouchInside(node:getTouchNode(), x, y) then
                    local des = node:getDes()
                    local title = node:getTitle()
                    self.ui.m_tipNode:setVisible(true)
                    self.ui.m_tipDes:setString(getLang(des))
                    self.ui.m_tipTitle:setString(getLang(title))
                    return true
                end 
            end
        end
    end
    return false
end

function GreenMileStoneCell:onTouchMoved(x, y)

end

function GreenMileStoneCell:onTouchEnded(x, y)
    self.ui.m_tipNode:setVisible(false)
    if self.m_state == TASKSTATE.Complete then
        GreenMileStoneController:requestReward(self.m_info.taskId)
        return
    end
end

function GreenMileStoneCell:onClickRank()
	local type = self.m_xmlData.rank_jump_type
    if type == "1" then
        --PopupViewController:call("removeAllPopupView")
        local view = Drequire("game.rank.AllianceRankView"):create(4)
        PopupViewController:addPopupInView(view)
    elseif type == "2" then
        --PopupViewController:call("removeAllPopupView")
        local view = Drequire("game.rank.PlayerRankListView"):create(14)
        PopupViewController:addPopupInView(view)
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

return GreenMileStoneCell
