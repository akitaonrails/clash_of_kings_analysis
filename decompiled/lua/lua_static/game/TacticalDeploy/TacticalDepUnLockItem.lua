local ArmyTypePic={
    [1]="aormation_soldier_1.png",
    [2]="aormation_soldier_2.png",
    [3]="aormation_soldier_3.png",
    [4]="aormation_soldier_4.png",
    [5]="aormation_soldier_5.png",
    [6]="aormation_soldier_6.png",
    [7]="aormation_soldier_8.png",
    [8]="aormation_soldier_7.png",
}

local BGColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}
local SPE_BUILD_FLAG = 9990001
local aormation_qid = 3701

local TacticalDepUnLockItem = class("TacticalDepUnLockItem",
	function()
		return CCNode:create()
	end
)

function TacticalDepUnLockItem:create(tbl,viewSize)
    local node = TacticalDepUnLockItem.new()
    Drequire("game.TacticalDeploy.TacticalDepUnLockItem_ui"):create(node,0,viewSize)
	if node:initItem(tbl) then
		return node
	end
end

function TacticalDepUnLockItem:initItem(tbl)
    self.id = tbl.id
    self.armyType = tonumber(tbl.armyType)
    self.level = tonumber(tbl.level)
    self.maxLevel = tonumber(tbl.max_level)
    self.lessTime = tbl.finishTime/1000 - getTimeStamp()
    self.m_notClick = tbl.notClick
    if self.lessTime > 0 then
        self.ui.m_timeNode:setVisible(true)
    else
        self.ui.m_timeNode:setVisible(false)
    end
    
	self.key = self.id.."_"..tostring(self.armyType).."_"..tostring(self.level)
	self.ctl = TacticalDepController.getInstance()
	self.info = self.ctl.TacticalPropInfo[self.key]    
    local name = self.info.arms_name
    self.ui.m_name:setString(getLang(name).." Lv."..tostring(self.level))

    self.picName = ArmyTypePic[self.armyType]
    self.icon_spr = CCLoadSprite:createSprite(self.picName)
    self.icon_spr:setOpacity(255*0.85) 
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(self.icon_spr)
     
    self.ui.m_pSprRed:setVisible(false)
    self:changeColorBG()
    self:checkRedTipState()
    if self.m_notClick then
        self.ui.m_light_bg:setVisible(false)
    end
    return true
end

function TacticalDepUnLockItem:onClickSelf( )    
    if self.m_notClick then
        return
    end
       
    if self.lessTime > 0 then
        local view = Drequire("game.TacticalDeploy.TacticalDepLvUpView"):create(self.key,1)
        PopupViewController:addPopupView(view)        
    else
        local view = Drequire("game.TacticalDeploy.TacticalDepLvUpView"):create(self.key)
        PopupViewController:addPopupView(view)
    end
end

function TacticalDepUnLockItem:onEnter()
    CCCommonUtilsForLua:call("setSpriteGray", self.icon_spr,  self.lessTime<0) 
    if self.entery ~= nil then
        self.entery = nil
    end
    if self.lessTime > 0 then
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 1, false))
    end
end

function TacticalDepUnLockItem:onExit()
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

--同步队列信息
function TacticalDepUnLockItem:updateTime(dt)    
    local now = getWorldTime()
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)
    if qid == QID_MAX then
        self.ui.m_timeNode:setVisible(false)
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
        if self.lessTime >= 0 then
            dump(self.lessTime,"hxq self.lessTime is ")
            CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.refreshView")
        end
    else       
        local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
        local qInfo = allQueuesInfo[qid]
        if qInfo then
            local finishTime = qInfo:getProperty("finishTime")
            local lessTime = finishTime - now
            if lessTime >= 0 then
                self.ui.m_time:setString(CC_SECTOA(lessTime))           
            end
        end
    end
end

--设置高亮颜色
function TacticalDepUnLockItem:setBGLight()
    if self.lessTime < 0 then
        self.ui.m_light_bg:setOpacity(0)
        CCCommonUtilsForLua:call("setSpriteGray", self.icon_spr, true)
        self.icon_spr:setOpacity(255*0.85)
    else
        self.ui.m_light_bg:setOpacity(255)
        CCCommonUtilsForLua:call("setSpriteGray", self.icon_spr, false)
    end    
end

function TacticalDepUnLockItem:changeColorBG()
    self.ui.m_sprBgNode:removeAllChildren()
    if self.info then
        local color = tonumber(self.info.picture_color) or 1
        local sprName = BGColor[color]
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            local sprite = CCLoadSprite:createSprite(sprName)
            sprite:setOpacity(255*0.75)
            self.ui.m_sprBgNode:addChild(sprite)
        end
    end
end


--检查是否加载小红点
function TacticalDepUnLockItem:checkRedTipState()
    self.ui.m_pSprRed:setVisible(false)
    if self.level == self.maxLevel or self.m_notClick then
        return
    end
    local state = self.ctl:checkRedTipState(self.id,self.armyType,self.level) 
    if state then
        self.ui.m_pSprRed:setVisible(true)
    end
end

return TacticalDepUnLockItem