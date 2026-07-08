local COSThroneDragon = class("COSThroneDragon",function()
    return cc.Layer:create()
end)

local DRAGON_NORMAL = 1
local DRAGON_GJ = 2
local DRAGON_FIRE = 3

function COSThroneDragon:create(dict)
    -- local data = dictToLuaTable(dict)    
    local dragon = COSThroneDragon.new()
    dragon:initView(dict)
end

function COSThroneDragon:initView(dict) 
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
    self:registerScriptHandler(onNodeEvent)
      
    local batchNode = nil 
    if dict:objectForKey("parentNode") then
        batchNode = dict:objectForKey("parentNode")
    end
    if batchNode then
        batchNode:removeChildByTag(25)
        batchNode:addChild(self)       
        self:setTag(25)
        self.state = 1
        self.dragonNode = cc.Node:create()
        self.dragonNode:setPosition(ccp(20,300))
        self.dragonNode:setScale(1.2)
        self:addChild(self.dragonNode)
        self:addFrameByState()
    end
    
end


--state:0 待击  1:攻击
--[[ 
    龙状态：
    待击：
        sk_COSDragon_daiji.atlas
        COSDragon_daiji.json

    攻击分两层：龙，火焰（层级顺序）
        龙：
        sk_COSDragon_gongji.atlas
        COSDragon_gongji.json

        火焰：
        sk_COSDragon_gongji.atlas
        COSDragon_gongji_fire.json
 ]]
function COSThroneDragon:addFrameByState() 
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"

    local function creatAniObj(json,atlas)
        if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then 
                animationObj:setToSetupPose()
                animationObj:setTag(25)                
                animationObj:setScale(1)
                return animationObj 
            end
        end
    end

    local json = dpath .. "COSDragon_daiji.json"
    local atlas = dpath .. "sk_COSDragon_daiji.atlas"
    local animationObj = creatAniObj(json,atlas)
    if animationObj then        
        animationObj:setAnimation(0, "dj", true)
        animationObj:setTag(DRAGON_NORMAL)
        self.dragonNode:addChild(animationObj)
    end

    if self.state == 1 then
        --创建龙
        json = dpath .. "COSDragon_gongji.json"
        atlas = dpath .. "sk_COSDragon_gongji.atlas"
        local animationObj_2 = creatAniObj(json,atlas)
        if animationObj_2 then           
            animationObj_2:setTag(DRAGON_GJ)
            animationObj_2:setVisible(false)
            animationObj_2:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.dragonNode:addChild(animationObj_2)
        end

        --创建龙焰
        json = dpath .. "COSDragon_gongji_fire.json"
        atlas = dpath .. "sk_COSDragon_gongji.atlas"
        local animationObj_3 = creatAniObj(json,atlas)
        if animationObj_3 then            
            animationObj_3:setTag(DRAGON_FIRE)
            animationObj_3:setVisible(false)
            self.dragonNode:addChild(animationObj_3)
        end
    end

end

function COSThroneDragon:onEnter()
    registerScriptObserver(self,self.refreshView,"msg.COSDataChange.refreshView")
    --测试
    -- if self.entery ~= nil then
    --     self.entery = nil
    -- end      
    -- self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 30, false))
end

function COSThroneDragon:onExit()    
    unregisterScriptObserver(self,"msg.COSDataChange.refreshView")
    -- if self.entry then
	-- 	self:getScheduler():unscheduleScriptEntry(self.entry)
	-- 	self.entry = nil
    -- end 
end

function COSThroneDragon:refreshView(data)
    -- if data == nil then
    --     return
    -- end
    self:showDragonBattleAni()
end

--播放龙攻击动画
function COSThroneDragon:showDragonBattleAni()
    if self.dragonNode == nil or self.state ~= 1 then
        return
    end
    
    local dragonNorAni = self.dragonNode:getChildByTag(DRAGON_NORMAL)
    if dragonNorAni then
        dragonNorAni:setVisible(false)
    end

    local dragonGJAni = self.dragonNode:getChildByTag(DRAGON_GJ)
    if dragonGJAni then
        dragonGJAni:setVisible(true)
        dragonGJAni:setAnimation(0, "dj", true)
    end

    local dragonFireAni = self.dragonNode:getChildByTag(DRAGON_FIRE)
    if dragonFireAni then
        dragonFireAni:setVisible(true)
        dragonFireAni:setAnimation(0, "dj", true)
    end
end

--测试...
function COSThroneDragon:updateTime(dt)
    self:showDragonBattleAni()
end

function COSThroneDragon:spineEventHandler(event)
    -- dump(event.loopCount,"hxq loopCount is ")
    if event.animation == "dj" and event.loopCount >= 3 then
        local dragonNorAni = self.dragonNode:getChildByTag(DRAGON_NORMAL)
        if dragonNorAni then
            dragonNorAni:setVisible(true)
        end

        local dragonGJAni = self.dragonNode:getChildByTag(DRAGON_GJ)
        if dragonGJAni then
            dragonGJAni:setVisible(false)            
        end

        local dragonFireAni = self.dragonNode:getChildByTag(DRAGON_FIRE)
        if dragonFireAni then
            dragonFireAni:setVisible(false)            
        end
    end
end
return COSThroneDragon
