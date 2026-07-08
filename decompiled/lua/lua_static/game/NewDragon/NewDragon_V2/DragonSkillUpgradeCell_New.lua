local DragonSkillUpgradeCell_New = class("DragonSkillUpgradeCell_New", function()
        return CCTableViewCell:new()
    end
)
DragonSkillUpgradeCell_New.__index = DragonSkillUpgradeCell_New

------------------------------------------ DragonSkillUpgradeCell_New Start --------------------------------------------
local specialSKillIds = {
    ["4910252"] = 1
    ,["4910253"] = 1
    ,["4910254"] = 1
    ,["4910255"] = 1
    ,["4910256"] = 1
    ,["4910257"] = 1
}
function DragonSkillUpgradeCell_New:create(idx)
	local view = DragonSkillUpgradeCell_New.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonSkillUpgradeCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonSkillUpgradeCell_New:initView()
    self.touchLayer = cc.Layer:create()
    self.touchLayer:setContentSize(cc.size(self:getContentSize().width,self:getContentSize().height-20))
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:initEditBox()
    self.m_useEditTxt:setText(0)
    return true
end
function DragonSkillUpgradeCell_New:initEditBox(  )
    local editSize = cc.size(80, 30)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    local editPic = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
    editPic:setContentSize(editSize)
    editPic:setInsetBottom(10)
    editPic:setInsetTop(10)
    editPic:setInsetRight(10)
    editPic:setInsetLeft(10)

    self.m_useEditTxt = CCEditBox:create(editSize, editPic)
    self.m_useEditTxt:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_useEditTxt:setMaxLength(12)
    self.m_useEditTxt:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_useEditTxt:setPosition(0,0)
    self.ui.m_useEditNode:addChild(self.m_useEditTxt)

    local function editCB (strEventName,pSender)  
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged()     
        end
    end
    self.m_useEditTxt:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

end
function DragonSkillUpgradeCell_New:editBoxTextChanged( ... )
    
end

function DragonSkillUpgradeCell_New:editBoxReturn()
    if self.isLock == 1 then
        self.m_useEditTxt:setText("0")
        return
    end
    
    self.rootView:selectSkillTools(self.itemId,self.level,0,self.exp_type)

    local numStr = self.m_useEditTxt:getText()
    local num = 0
    if (numStr ~= "") then
        num = string.gsub(numStr, ",", "")
        num = atoi(num)
    end
    
    local numMax = self:getNumMax()
    num = math.min(math.max(0, num),numMax)
    num = math.min(num, self:getMaxNumToMaxLevel(num))
    self.m_useEditTxt:setText(CC_CMDITOA(num))    
    self:changeToolNums()
end

--检查输入框可输入最大值
function DragonSkillUpgradeCell_New:getMaxNumToMaxLevel(numMax)
    local num = 0
    local new_num = self.rootView:getCanUseSkillMaxNum(self.itemId,self.level,numMax,self.exp_type)
    return new_num
end

function DragonSkillUpgradeCell_New:getNumMax( )
    return self.count
end

function DragonSkillUpgradeCell_New:changeToolNums()
    local numStr = self.m_useEditTxt:getText()
    local num = 0
    if (numStr ~= "") then
        num = string.gsub(numStr, ",", "")
        num = atoi(num)
    end
    self.data.selectNum = num
    self.rootView:selectSkillTools(self.itemId,self.level,num,self.exp_type)
end

function DragonSkillUpgradeCell_New:refreshCell(info, idx)
    self.idx = idx
    self.data = info
    self.uuid = info.uuid
    self.dragonUuid = info.dragonUuid
    self.rootView = info.rootView
    self.count = info.count
    self.itemId = info.itemId
    self.level = info.level
    self.isLock = info.lock -- 0:未锁 1:已锁    
    self.selectNum = info.selectNum
    self.m_useEditTxt:setText(tostring(self.selectNum))
    self.exp_type = info.exp_type
    self.quality = info.quality

    --头像
    local pic = info.icon
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 70, true)
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", self.quality)
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 70, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)

    local isSp = self:checkIsSpecial(self.itemId)
    if self.exp_type == 0 and isSp == 0 then
        self.ui.m_picNode:addChild(spr)
    else
        local itemData = {
            type = self.exp_type ~= 0 and 0 or 2,
            itemId = self.itemId,
        }
        local iconNode = cc.Node:create()
        LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 70, nil, nil, nil, true)
        if iconNode then
            iconNode:removeChildByTag(GOODS_BG_TAG)
            self.ui.m_picNode:addChild(iconNode)
        end
    end

    self.ui.m_toolCount:setString(CC_ITOA(self.count))

    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_reduceSpr, false)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_addSpr, false)
    
    --技能描述
    if self.exp_type == 0 then
        self:setSkillLockIcon()
    end
    if self.exp_type == 0 and isSp == 0 then
        local descNum = DragonController:getDragonSkillDescValue(self.itemId, self.level, true, true)
        local str = info.name.." Lv."..tostring(self.level).."\n"
        local descDialog = info.desc
        str = str..getLang(descDialog, descNum)
        self.ui.m_desLabel:setString(str)
        self.ui.m_desLabel2:setString("")
    else
        self.ui.m_desLabel:setString("")
        local str = info.name
        if isSp == 1 then
            str = table.concat({info.name,' Lv.',self.quality+1})
        end
        self.ui.m_desLabel2:setString(str)
    end
end

--如果是技能，显示加解锁
function DragonSkillUpgradeCell_New:setSkillLockIcon()
    local suoPicName = "ICON_suo02.png"
    --显示技能锁
    if self.isLock == 1 then
        suoPicName = "ICON_suo01.png"
        self.m_useEditTxt:setText("0")
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_reduceSpr, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_addSpr, true)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_reduceSpr, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_addSpr, false)
    end
    local suoSpr = CCLoadSprite:call("createSprite",suoPicName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", suoSpr, 50, true)
    self.ui.m_picNode:addChild(suoSpr)
    suoSpr:setPosition(ccp(25,25))
end

function DragonSkillUpgradeCell_New:resetEditValue()
    self.m_useEditTxt:setText(0)
end

function DragonSkillUpgradeCell_New:onEnter()
    registerScriptObserver(self, self.resetEditValue, "msg.DragonSkillUpgradeCell_New.reset")
end

function DragonSkillUpgradeCell_New:onExit()
    unregisterScriptObserver(self, "msg.DragonSkillUpgradeCell_New.reset")
end

function DragonSkillUpgradeCell_New:onTouchBegan(x, y)
    self.touchType = 0
    self.touchTime = 0
    if isTouchInside(self.ui.m_reduceSpr,x,y) then
        self.touchType = -1
        if self.m_reduceAuto then
            -- self:getScheduler():unscheduleScriptEntry(self.m_reduceAuto)
            unCommonScheduleScriptFunc(self.m_reduceAuto)
            self.m_reduceAuto = nil
        end
        -- self.m_reduceAuto = self:getScheduler():scheduleScriptFunc(function(dt) self:autoChange(dt) end, 0, false)    
        self.m_reduceAuto = commonScheduleScriptFunc(self, self.autoChange, 0)
    end
    if isTouchInside(self.ui.m_addSpr,x,y) then
        self.touchType = 1
        if self.m_addAuto then
            -- self:getScheduler():unscheduleScriptEntry(self.m_addAuto)
            unCommonScheduleScriptFunc(self.m_addAuto)
            self.m_addAuto = nil
        end
        -- self.m_addAuto = self:getScheduler():scheduleScriptFunc(function(dt) self:autoChange(dt) end, 0, false)      
        self.m_addAuto = commonScheduleScriptFunc(self, self.autoChange, 0)
    end
    return true

end

function DragonSkillUpgradeCell_New:onTouchMoved(x, y)

end

function DragonSkillUpgradeCell_New:onTouchEnded(x, y)
    if self.touchType == 1 then
        self:addSelectNum()
        if self.m_addAuto then
            -- self:getScheduler():unscheduleScriptEntry(self.m_addAuto)
            unCommonScheduleScriptFunc(self.m_addAuto)
            self.m_addAuto = nil
        end
    elseif self.touchType == -1 then
        self:reduceSelectNum()
        if self.m_reduceAuto then
            -- self:getScheduler():unscheduleScriptEntry(self.m_reduceAuto)
            unCommonScheduleScriptFunc(self.m_reduceAuto)           
            self.m_reduceAuto = nil
        end
    end
    self.touchType = 0
    self.touchTime = 0
end

function DragonSkillUpgradeCell_New:autoChange(dt)
    self.touchTime = self.touchTime + dt
    if self.touchTime >= 1 and self.touchType ~= 0 then
        self.touchTime = 2
        if self.touchType == -1 then
            self:reduceSelectNum()
        elseif self.touchType == 1 then
            self:addSelectNum()
        end
    end
end

function DragonSkillUpgradeCell_New:reduceSelectNum( )
    if self.isLock == 1 then
        return
    end
    local numStr = self.m_useEditTxt:getText()
    local num = 0
    if (numStr ~= "") then
        num = string.gsub(numStr, ",", "")
        num = atoi(num)
    end
    num = num - 1
    if num < 0 then
        return
    end
    local numMax = self:getNumMax()
    num = math.max(0, num)
    self.m_useEditTxt:setText(CC_CMDITOA(num))
    self:changeToolNums()
end
function DragonSkillUpgradeCell_New:addSelectNum(  )
    if self.isLock == 1 or self.rootView.editLock then
        return
    end
   local numStr = self.m_useEditTxt:getText()
    local num = 0
    if (numStr ~= "") then
        num = string.gsub(numStr, ",", "")
        num = atoi(num)
    end
    num = num + 1
    local numMax = self:getNumMax()
    num = math.min(num, numMax)
    self.m_useEditTxt:setText(CC_CMDITOA(num))
    self:changeToolNums()
end

--解锁/加锁
function DragonSkillUpgradeCell_New:onClickLock()
    if self.exp_type == 1 then
        return
    end
    local lock = 0 --0:加锁；1:解锁
    if self.isLock == 1 then
        lock = 1 
    end
    local skillUuids = {}
    local key = tostring(self.itemId)..";"..tostring(self.level)
    local uuids = self.rootView.lockArrTbl[key] or ""
    skillUuids = string.split(uuids,";")
    if #skillUuids > 0 then
        local cmd = NewDragonSkillLockCmd.create(lock, skillUuids)
        cmd:send()
    end
end

function DragonSkillUpgradeCell_New:checkIsSpecial(itemId)
    return specialSKillIds[itemId] or 0
end

return DragonSkillUpgradeCell_New

