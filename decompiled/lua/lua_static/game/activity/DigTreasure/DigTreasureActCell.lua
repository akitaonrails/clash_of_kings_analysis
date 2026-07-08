----------------------------
-- Author: Elex
-- Date: 2023-09-17 Sunday
-- Description: 挖宝-格子
----------------------------
local DigTreasureActCell = class("DigTreasureActCell", cc.TableViewCell)
function DigTreasureActCell:create(listNode)
    local cell = DigTreasureActCell.new(listNode)
    Drequire("game.activity.DigTreasure.DigTreasureActCell_ui"):create(cell, 0)
    return cell
end

function DigTreasureActCell:ctor()
    self.m_digState = 0 --挖宝状态 0：未挖 1:挖宝中
    self.m_data = {}
    self.ctrl = require("game.activity.DigTreasure.DigTreasureController").getInstance()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end
-- 展示动画
function DigTreasureActCell:showSpine( )
    if self.ctrl.m_bigRewardIndex ~= "-1" and self.ctrl.m_bigRewardIndex == self.m_data.index then 
        self:playBigRewardAct()    
    end
    self:playAct()
end
-- 挖宝动画
function DigTreasureActCell:playAct(event)
    local json = "wabaouibaokai.json"
	local atlas = "sk_wabaouibaokai.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, animationName, false)
			animationObj:setPosition(0, 0)
			self.ui.m_nodeResultAni:addChild(animationObj)
		end
	end
end

function DigTreasureActCell:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "wa" then 	
            self.animationObj:setToSetupPose()      
			--self.animationObj:removeFromParentAndCleanup(true)   
		end
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			--self:shakeAndClearScreen()
		end
	end
end

function DigTreasureActCell:refreshCell(data)
    local itemId = data.rewardItemId
    self.m_data = data
    self.m_digState = atoi(data.isDig)
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_nodeItemAni:removeAllChildren()
    if  self.ctrl.m_bigRewardIndex == "-1" then
        self.ui.m_particleNode:removeAllChildren()
    end
    local num = ""
    if data.rewardItemNum then
        num = "X"..data.rewardItemNum
    end
    self.ui.m_iconNumLabel:setString(num)
    -- 道具
    if itemId == "36012947" then
        self.ui.m_iconNumLabel:setString("")
    end
    if itemId then
        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = 0,
                                itemId = atoi(itemId),
                            },
                iconNode = self.ui.m_itemNode,
                iconSize = 94,
                beTouch = true,
            }
        )
    end
    local iconBg = self.ui.m_itemNode:getChildByTag(GOODS_BG_TAG)
    if iconBg then
        local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", configColor)
        local spriteframe = CCLoadSprite:call("loadResource", "wabao_ka2.png")
        iconBg:setDisplayFrame(spriteframe)
    end
    -- 是否挖开
    if data.isDig == "1" then
        self.ui.m_normalSp:setVisible(false)
    else
        self.ui.m_normalSp:setVisible(true)
    end

    if data.rewardItemNum and data.multiple and tonumber(data.multiple) > 1 then
        local callFunc = cc.CallFunc:create(function ( ... )
            local addNum = tonumber(data.rewardItemNum) * tonumber(data.multiple) - tonumber(data.rewardItemNum)
            self:startGoldChangeAni(tonumber(data.rewardItemNum),addNum)
            data.multiple = "1"
        end)
        print("*************** multiple ="..tonumber(data.multiple))
        local delTime = 0.5
        if not self.ctrl.m_isSkipAct then
            delTime = 1.5
            if not table.isNilOrEmpty(self.ctrl.m_extrasExtraGrid ) then
                delTime = 4.5
            elseif not table.isNilOrEmpty(self.ctrl.m_extrasGrid ) then
                delTime = 3
            end
        end
        local sequence = cc.Sequence:create(cc.DelayTime:create(delTime),callFunc)
        self:runAction(sequence)
    end
end

function DigTreasureActCell:setNormalSpVisible(isShow)
    self.ui.m_normalSp:setVisible(isShow)
end

--大奖动画
function DigTreasureActCell:playBigRewardAct()
    self:addTodayParticle(true)
end

--挖奖动画
function DigTreasureActCell:playDigAnimation()
    -- if self.m_digState == 1 then
    --     return
    -- end
    runTimeDelayFunc(self, function()            
        self:showSpine()
        self.ui.m_normalSp:setVisible(false)
    end, 0.7)   
end

function DigTreasureActCell:playDigAnimation1()     
    self:showSpine()
    self.ui.m_normalSp:setVisible(false)
end

function DigTreasureActCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "GodGift.SelectDone")
end

function DigTreasureActCell:onExit()
    unregisterScriptObserver(self, "GodGift.SelectDone")
end

function DigTreasureActCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) and self.m_digState == 0 then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function DigTreasureActCell:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
        if self.ctrl.m_canDigTreasure then
            CCSafeNotificationCenter:postNotification("DIG_TREASURE_ANI_CALLBACK", CCInteger:create(atoi(self.m_data.index)))
        end
    end
end

function DigTreasureActCell:addTodayParticle(isShow)
    self.ui.m_particleNode:removeAllChildren()
    if isShow then 
        --for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(0))
            particle:setScale(1.6)
            self.ui.m_particleNode:addChild(particle, -1)
        --end
    end
    self.ui.m_particleNode:setVisible(isShow)
end

function DigTreasureActCell:addParticle()
    for i = 0, 2 do
        if i ~= 1 then 
            local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
            particle:setScale(1.5)
            particle:setAnchorPoint(ccp(0,0))
            self.ui.m_nodeItemAni:addChild(particle)
            particle:setContentSize(cc.size(9999, 9999))
        end
    end
end

-- 数字跳分 数字不为0的部分跳分，类似轮盘
function DigTreasureActCell:startGoldChangeAni(oldNum,addNum)
    local oldNum = oldNum
    local addNum = addNum
    local totalNum = oldNum + addNum

    self.ui.m_iconNumLabel:stopAllActions()
    local dt = 1 / addNum
    local num = 0
 
    local rep = cc.Repeat:create(cc.Sequence:create(cc.CallFunc:create(function()
        num = num + (addNum/100)
        local tempNum = oldNum + num
        local _tempNum = math.floor(tempNum)
        self.ui.m_iconNumLabel:setString("X".._tempNum)
        if tempNum >= totalNum then
            self.totalGold = totalNum
            self.ui.m_iconNumLabel:setString("X"..totalNum)
            self.ui.m_iconNumLabel:stopAllActions()
        end
    end),cc.DelayTime:create(0.01)),101)
    self.ui.m_iconNumLabel:runAction(rep)
end
return DigTreasureActCell