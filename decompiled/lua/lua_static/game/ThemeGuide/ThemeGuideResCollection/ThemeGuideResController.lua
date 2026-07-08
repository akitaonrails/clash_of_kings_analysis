-- @Author: yanwei
-- @Date: 2022-02-21 11:17:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:17:50
-- PVE 控制类
local ThemeGuideResController = class('ThemeGuideResController')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()

local instance = nil

 ThemeGuideResController.COLLOECT_TIME = 60  --秒
-- -1 发生错误 0  为解锁 1 可解锁  2，已解锁不可收集 3 已解锁可收集
ThemeGuideResController.COLLOECT_STATE = {
    ERROR = -1,
    LOCK = 0,
    UNLOCKING = 1,
    NOT_COLLECTABLE = 2,
    COLLECTABLE = 3,
}

function ThemeGuideResController:getInstance()
    if not instance then
        instance = ThemeGuideResController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function ThemeGuideResController:purge()
    instance = nil
end

function ThemeGuideResController:ctor()
    
end


function ThemeGuideResController:getSpineByName(name)
     
    local jsonName = name..".json"
    local fileName = "sk_"..name..".atlas"
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function ThemeGuideResController:init()
     
     self.xml_theme_pve_collect = luaXmlController:getGroupByKey("luaxml_activity_theme_pve_collect")
    -- CCCommonUtilsForLua:getGroupByKey("activity_theme_sub")
     self.collectData = {}
     self.power = 1500 --暂时代替 
end

function ThemeGuideResController:getResConfig() -- 目前不需要这个 先保留
    -- body
    if self.resConfig  then  return  self.resConfig  end
        -- body 
    self.resConfig = {}
    local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
    local  config =  ThemeGuideCtl:getSubConfigByMain(ThemeGuideCtl:getFirstOnPage())

    for k,v in pairs(config) do 
       
       if v.type == ThemeGuideCtl.ICON_TYPE.kuang then
        -- body
          self.resConfig[v.gotype_para] = v.gotype_para
       end
    end 

    return  self.resConfig
end

function ThemeGuideResController:openResView(movePos,id) --开启活动 ui 
    -- body
    local view = Drequire("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResView"):create(movePos,id)
    PopupViewController:addPopupView(view)
end

function ThemeGuideResController:isOpen()
     return true
end



function ThemeGuideResController:playNodeShakeState(node)
    -- 晃动动画
    node:stopAllActions()
    node:setRotation(0)
    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateBy:create(0.1, 15)
    local rt2 = cc.RotateBy:create(0.1, -30)
    local rt3 = cc.RotateBy:create(0.1, 22)
    local rt4 = cc.RotateBy:create(0.1, -14)
    local rt5 = cc.RotateBy:create(0.1, 7)
    local dt = cc.DelayTime:create(2)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    node:runAction(cc.RepeatForever:create(seq))
    node:setVisible(true)
end


function ThemeGuideResController:getResSprite(pngName)
   
    local picFrame = CCLoadSprite:call("getSF", pngName)
    return picFrame and cc.Sprite:createWithSpriteFrame(picFrame) or nil 
end 


function ThemeGuideResController:requestCollectdata()
    local _,id = ThemeGuideCtl:getFirstOnPage() 
    local state = 1
    if id == ThemeGuideCtl.MainId.dunhuang2 then
        if not self.subConfig then 
            local subConfigs = ThemeGuideCtl:getSubConfigByMain(id)
            for k,v in pairs(subConfigs) do 
                if v.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 and v.activity_id == "57691" then
                   self.subConfig = v
                   break
                end
            end 
        end
        state = ThemeGuideCtl:getConfigState(self.subConfig)
    end

    if state == 1 then 
        utils.requestServer('theme_pve.collect_data', 
        {}, nil, function ( tbl )
          self:UpdateCollect(tbl.data,tbl.canArray)
          gNotifierCenter:trigger("MSG_COLLECT_UPDATE")
        end ,nil)
    end
end


function ThemeGuideResController:isCollect(type)

    if not  self.collect_data then return self.COLLOECT_STATE.ERROR,nil end
    local  collect = self.collect_data[type]
    if collect then --如果有在开启状态

        if collect.flag == "1" then --已经解锁
            -- body 
            local lastCollectTime = tonumber(collect.time)
            if   lastCollectTime < 0  then  return false end 
            local dTime  = (getTimeStamp()  -  lastCollectTime)
            return   dTime >=  ThemeGuideResController.COLLOECT_TIME ,collect

        end 
    end 
    
    return false

end
-- -1 发生错误 0  为解锁 1 可解锁  2，已解锁不可收集 3 可收集
function ThemeGuideResController:getCollectState(type) --得道解锁状体
    -- body
    if not  self.collect_data then return self.COLLOECT_STATE.ERROR,nil end
        -- body
    
    local  collect = self.collect_data[type]
    if collect then --如果有在开启状态
        -- body
        if collect.flag == "1" then --已经解锁
            -- body 
            local lastCollectTime = tonumber(collect.time)
            if   lastCollectTime < 0  then  return self.COLLOECT_STATE.NOT_COLLECTABLE,collect end 
            local dTime  = (getTimeStamp()  -  lastCollectTime)
            return   dTime >=  ThemeGuideResController.COLLOECT_TIME  and self.COLLOECT_STATE.COLLECTABLE  or self.COLLOECT_STATE.NOT_COLLECTABLE ,collect

        elseif collect.flag == "2" then
             
            return  self.COLLOECT_STATE.UNLOCKING,collect
        end 
    else
        return  self.COLLOECT_STATE.LOCK,self:getCollectData(type,"1")
    end

      return  self.COLLOECT_STATE.ERROR,nil
end


-- function ThemeGuideResController:getIsCollectOpen(type)
--     -- body
--       local _collect =  self:getCollectData(type,"1") --默认等级从1开始

--       if not _collect then
--         -- body
--         --数据错误
--         return  self.COLLOECT_STATE.ERROR,nil 
--       end

--       local openPower = sting.split(_collect.unlock)

--       return  tostring(openPower[2]) >= self.power  and self.COLLOECT_STATE.UNLOCKING or self.COLLOECT_STATE.UNLOCK ,_collect
-- end

function ThemeGuideResController:UpdateCollect(tbl,canArray) --得道解锁状体
    -- body
    self.collect_data = {}

    
    if tbl then
        -- body
        for k,v in pairs(tbl) do
        
            local collect = self:getCollectData(v.type,v.level)
            if collect then
                local  _collet = {}
                _collet.type = v.type
                _collet.level = v.level
                _collet.time =   v.time and v.time or -1   --  上一次采集时间
                _collet.production  = collect.production
                _collet.flag = v.flag
                _collet.max_storage = collect.max_storage
                
                _collet.name = collect.name
                _collet.id =  collect.id
                _collet.resource_item = collect.resource_item

                _collet.unlock_dialog = collect.unlock_dialog
                _collet.unlock_para = collect.unlock_para

                self.collect_data[v.type] = _collet

            end
        end 
    end
    
   
    if canArray then
        -- body 
        for k,v in pairs(canArray) do
        
            local collect = self:getCollectData(v.type,v.level)
            if collect then
                local  _collet = {}
                _collet.type = v.type
                _collet.level = v.level
                _collet.time =   v.time and v.time or -1   --  上一次采集时间
                _collet.production  = collect.production
                _collet.flag = v.flag
                _collet.max_storage = collect.max_storage

                _collet.name = collect.name
                _collet.id =  collect.id
                _collet.resource_item = collect.resource_item

                _collet.unlock_dialog = collect.unlock_dialog
                _collet.unlock_para = collect.unlock_para

                self.collect_data[v.type] = _collet
            end
        end 
    end
   

end



function ThemeGuideResController:getCollectData(type,level)
    -- body
   -- luaxml_activity_theme_pve_collect
    
    for k,v in pairs(self.xml_theme_pve_collect) do
        
       if v.type == type and v.level == level then
        -- body
          return   v 
       end
    end
   
    return nil 
end


-- ERROR = -1,
-- UNLOCK = 0,
-- UNLOCKING = 1,
-- NOT_COLLECTABLE = 2,
-- COLLECTABLE = 3,

function ThemeGuideResController:touchCollectIcon(config) 
    -- body
    local type = config.gotype_para  
    
    local  collect_state ,collect = self:getCollectState(type)

    if collect_state == self.COLLOECT_STATE.ERROR  then
        -- body
        return 
    end


    if collect_state == self.COLLOECT_STATE.LOCK  then --弹框
        -- body
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(collect.unlock_dialog or "",collect.unlock_para or ""))

    elseif collect_state == self.COLLOECT_STATE.UNLOCKING then
        -- body
        self:requestCollectUnlock(type,config)
    elseif collect_state == self.COLLOECT_STATE.NOT_COLLECTABLE then
        -- body 打开ui
        local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
        ThemeGuideCtl:JumpChangeView(config.id,false)

    elseif collect_state == self.COLLOECT_STATE.COLLECTABLE then
        self:requestCollectCollect(type,config)
    end
end

function ThemeGuideResController:func()
    -- body
end

function ThemeGuideResController:requestCollectUp(resType)
    -- body
    utils.requestServer( 'theme_pve.collect_up', 
    {{{"type",CCInteger:create(resType)}}}, nil, function ( tbl )
        
       -- tbl.data type level
    end ,nil)

end

function ThemeGuideResController:requestCollectUnlock(resType,config)
    -- body
    local Id =  config.id
    utils.requestServer( 'theme_pve.collect_unlock', 
    {{"type",CCInteger:create(resType)}}, nil, function ( tbl )
        
        
        if tbl.flag then
            -- body
            self:UpdateCollect(tbl.data,tbl.canArray)
            gNotifierCenter:trigger("MSG_COLLECT_UNLOCK",Id) --需要播放解锁动画
          
        end
    end ,nil)

end

function ThemeGuideResController:requestCollectCollect(resType,config)
    -- body
    local Id = config.id
    utils.requestServer( 'theme_pve.collect_collect', 
    {{"type",CCInteger:create(resType)}}, nil, function ( tbl )
        gNotifierCenter:trigger("MSG_COLLECT_COLLECT",{id = Id,data = tbl }) --需要播放收集动画，并修改状态
        gNotifierCenter:trigger("MSG_UPDATE_RED",Id)
        self:requestCollectdata()
    end ,nil)

end

return ThemeGuideResController