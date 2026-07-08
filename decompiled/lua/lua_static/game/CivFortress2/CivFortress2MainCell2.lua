--[[
    文明堡垒分城建造界面建筑单元格
    2018.9.12   Awen
]] 

ccb["CivFortress2MainCell2"] = ccb["CivFortress2MainCell2"] or {}

local CivFortress2MainCell2 = class("CivFortress2MainCell2", function()
    return cc.Layer:create()
end)

function CivFortress2MainCell2:create(data)
    local ret = CivFortress2MainCell2.new()
    Drequire("game.CivFortress2.CivFortress2MainCell2_ui"):create(ret)
    if ret:initView(data) then
        return ret
    end
    return nil
end

function CivFortress2MainCell2:initView(data)
    dump(data, "CivFortress2MainCell2:initView")

    self.v_data = data
    -- 背景框
    local _sprBg = nil
    if self.v_data.type == 1 then       -- 普通矿区
        _sprBg = CCLoadSprite:call("getSF", 'fortress2_bg_normal.png')
    elseif self.v_data.type == 2 then   -- 高级矿区
        _sprBg = CCLoadSprite:call("getSF", 'fortress2_bg_senior.png')
    end
    if _sprBg then
        self.ui.m_sprBg:setSpriteFrame(_sprBg)
    end
    self.ui.m_nodeTool:setVisible(false)
    -- 
	registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(true)

    return true
end

function CivFortress2MainCell2:refresh()
    Dprint("CivFortress2MainCell2:refresh-------", self.v_data.unlock,self.ui.m_nodeTool:isVisible())
  
    --self.ui.m_nodeTool:setVisible(false)    
   
    self.ui.m_nodeBuilding:setVisible(false)

    self.ui.m_nodeProcess:setVisible(false)
    self.ui.m_nodeFree:setVisible(false)
    self.ui.m_nodeGather:setVisible(false)
    
    self.ui.m_sprBuilding:setVisible(false)

    if (not self.v_data.unlock) then
        self.v_data.unlock = FunBuildController:call("isTileUnlock", self.v_data.pos)
    end

    self.ui.m_iconEmpty:stopAllActions()
    self.ui.m_sprBg:setVisible(true)
    self.ui.m_nodeEmpty:setVisible(true)
    if self.v_data.unlock then  --已解锁
    	self.v_buildingInfo = FunBuildController:call("getFunBuildForCivByPos", self.v_data.pos)
        if self.v_buildingInfo then   --已建造
            self.ui.m_nodeEmpty:setVisible(false)
            self.ui.m_iconEmpty:setVisible(false)
            self.ui.m_sprBg:setVisible(false)
            self.v_buildingLevel = self.v_buildingInfo:getProperty('level')
            self.v_buildingUuid = self.v_buildingInfo:getProperty('uuid')
           -- Dprint("CivFortress2MainCell2:refresh level", self.v_buildingLevel, self.v_buildingUuid)
            self.ui.m_nodeBuilding:setVisible(true)
            -- 等级
            self.ui.m_labelLv:setString(self.v_buildingLevel)

            -- 名称
            self.ui.m_labelName:setString(getLang(self.v_buildingInfo:getProperty('name')))

            -- 建筑图
            self.v_buildingItem = self.v_buildingInfo:getProperty('itemId')
            self.v_buildingId = CivFortress2Controller:getBuildingId(self.v_buildingItem, self.v_data.pos)
            local _buildFrameType = ''
            if self.v_buildingId ~= FUN_CIV_BUILD_MAIN then
                _buildFrameType = '_small'
            end
            local _buildFrameName = string.format('%s_%d%s.png', self.v_buildingInfo:getProperty('pic'), GlobalData:call("shared"):getProperty("contryResType"), _buildFrameType)
            --Dprint("CivFortress2MainCell2:refresh _buildFrame", self.v_buildingItem, self.v_buildingId, GlobalData:call("shared"):getProperty("contryResType"), 
              --  _buildFrameName)
            local _buildFrame = CCLoadSprite:call("getSF", _buildFrameName)
            local _isScale = false
            if _buildFrame == nil then
                _isScale = true
                _buildFrameName = string.format('%s_%d.png', self.v_buildingInfo:getProperty('pic'), GlobalData:call("shared"):getProperty("contryResType"))
                _buildFrame = CCLoadSprite:call("getSF", _buildFrameName)
            end

            if _buildFrame then
                self.ui.m_sprBuilding:setVisible(true)
                self.ui.m_sprBuilding:setSpriteFrame(_buildFrame)
            end
            if _isScale then
                if self.v_buildingId == FUN_CIV_BUILD_MAIN then
                    self.ui.m_sprBuilding:setScale(1)
                else
                    self.ui.m_sprBuilding:setScale(0.6)
                end
            end

            if not _buildFrame then
                _buildFrame = CCLoadSprite:call("getSF", 'res_bind_enter_icon.png')
                self.ui.m_sprBuilding:setVisible(true)
                self.ui.m_sprBuilding:setSpriteFrame(_buildFrame)
                self.ui.m_sprBuilding:setScale(1.6)
            end

            self.v_buildingState = self.v_buildingInfo:getProperty('state')
            self:showProcess()

            self.v_itemNum = self.v_buildingInfo:getProperty('m_itemNum')
            --Dprint("CivFortress2MainCell2:refresh self.v_itemNum", self.v_itemNum, self.v_buildingId, getLang(self.v_buildingInfo:getProperty('name'))) 

            if self.v_itemNum > 0 then        --当前可收集
                local _offsetTime = -(tonumber(CivFortress2Controller.v_intervalForGather) or 100)
                CivFortress2Controller:setResStamp( self.v_buildingItem, _offsetTime )
                self:showGather()
            elseif self.v_itemNum == 0 then   --当前不能收集，但是过一会可以
                self:hideGather(CCString:create('all'))
            else    --非资源矿
                self.ui.m_nodeGather:setVisible(false)
            end
        else
            self.ui.m_iconEmpty:setScale(1.2)
            local _frame = CCLoadSprite:call("getSF", 'ICON_jiahao.png')
            if _frame then
                self.ui.m_iconEmpty:setSpriteFrame(_frame)
            end
        end
    else    --未解锁
        if self.v_data.quick_building then
            local _list = string.split(self.v_data.quick_building, ";")
            if #_list == 2 then
                local _pic = CCCommonUtilsForLua:call("getPropByIdGroup", "building_2nd",_list[1], "pic")
                local _buildFrameType = ''
                if self.v_buildingId ~= FUN_CIV_BUILD_MAIN then
                    _buildFrameType = '_small'
                end
                local _buildFrameName = string.format('%s_%d%s.png', _pic, GlobalData:call("shared"):getProperty("contryResType"), _buildFrameType)
                local _buildFrame = CCLoadSprite:call("getSF", _buildFrameName)
                local _isScale = false
                if _buildFrame == nil then
                    _isScale = true
                    _buildFrameName = string.format('%s_%d.png', _pic, GlobalData:call("shared"):getProperty("contryResType"))
                    _buildFrame = CCLoadSprite:call("getSF", _buildFrameName)
                end
                if _buildFrame == nil then
                    _isScale = false
                    _buildFrame = CCLoadSprite:call("getSF", 'res_bind_enter_icon.png')
                    self.ui.m_sprBuilding:setScale(1.6)
                end
    
                if _buildFrame then
                    self.ui.m_nodeEmpty:setVisible(false)
                    self.ui.m_sprBg:setVisible(false)
                    self.ui.m_nodeBuilding:setVisible(true)
                    self.ui.m_sprBuilding:setVisible(true)
                    self.ui.m_sprBuilding:setSpriteFrame(_buildFrame)
                    if _isScale then
                        self.ui.m_sprBuilding:setScale(0.6)
                    end

                    -- 名称
                    local _name = CCCommonUtilsForLua:call("getPropByIdGroup", "building_2nd",_list[1], "name")
                    self.ui.m_labelName:setString(getLang(_name))

                    -- 等级
                    self.ui.m_labelLv:setString(_list[2])
                end

            end
        end
        CCLoadSprite:call("doResourceByCommonIndex", 3, true)
        local _frame = CCLoadSprite:call("getSF", 'ICON_suo01.png')
        if _frame then
            self.ui.m_iconEmpty:setSpriteFrame(_frame)
            self.ui.m_iconEmpty:setScale(1)

            if self:canUnlock() == 0 then
                local _rt0 = cc.RotateTo:create(0.01, 0)
                local _rt1 = cc.RotateBy:create(0.1, 30)
                local _rt2 = cc.RotateBy:create(0.1, -60)
                local _rt3 = cc.RotateBy:create(0.1, 44)
                local _rt4 = cc.RotateBy:create(0.1, -28)
                local _rt5 = cc.RotateBy:create(0.1, 14)
                local _dt = cc.DelayTime:create(1)
                local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
                self.ui.m_iconEmpty:runAction(cc.RepeatForever:create(_seq))
            end
        else
            self.ui.m_iconEmpty:setVisible(false)
        end
    end 

      Dprint("CivFortress2MainCell2:refresh-------end", self.ui.m_nodeTool:isVisible())   
end

function CivFortress2MainCell2:canUnlock(  )
    local _info = FunBuildController:call("getFunBuildForCivByPos", 100)
    if _info then
        local _level = _info:getProperty('level')
        local _unlockLevel = tonumber(self.v_data.unlockLevel) or 0
        if _level >= _unlockLevel then
            Dprint("CivFortress2MainCell2:canUnlock preid", self.v_data.pre_id)
            if self.v_data.pre_id then
                local _pos = CCCommonUtilsForLua:call("getPropByIdGroup", "position_unlock_2nd", self.v_data.pre_id, "position")
                Dprint("CivFortress2MainCell2:canUnlock _pos", _pos, FunBuildController:call("isTileUnlock", _pos))
                _pos = tonumber(_pos) or 0
                if FunBuildController:call("isTileUnlock", _pos) then
                    return 0    -- 可解锁
                else
                    return 1    -- 前置建筑未解锁
                end
            end
            return 0            -- 可解锁
        end
    end
    return -1                   -- 不能解锁
end

--------------------------------------------------------
-- 显示进度条
function CivFortress2MainCell2:showProcess(  )
    Dprint("CivFortress2MainCell2:showProcess", self.v_buildingState)
    self.ui.m_nodeProcess:setVisible(false)
    
    if self.v_buildingState == FUN_BUILD_INIT or self.v_buildingState == FUN_BUILD_CREATE or self.v_buildingState == FUN_BUILD_UPING or self.v_buildingState == FUN_BUILD_DESTROY then
        local _time = self.v_buildingInfo:getProperty('updateTime') - GlobalData:call("getWorldTime")
        Dprint("CivFortress2MainCell2:showProcess _time",_time)
        if _time > 0 then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_CIV_FORTRESS)
            local queueinfo = QueueController:call("getQueueInfoByQid", qid)
            if qid == QID_MAX then
                return
            end
            self.v_processTotalTime = queueinfo:getProperty("totalTime")
            self.v_processTotalTime = math.max(1, self.v_processTotalTime)

            self.ui.m_nodeProcess:setVisible(true)
            self:updateProcess()
            if self.v_scheduleProcess then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleProcess)
            end	    
            self.v_scheduleProcess = self:getScheduler():scheduleScriptFunc(function(dt) self:updateProcess() end, 1, false)
        end
    end
end

-- 更新进度条
function CivFortress2MainCell2:updateProcess(  )
    if self.v_buildingInfo then
        local _time = atoi((self.v_buildingInfo:getProperty('updateTime') or 0) - GlobalData:call("getWorldTime"))
        -- Dprint("CivFortress2MainCell2:updateProcess", _time)
        if _time > 0 then
            self.ui.m_labelProcessTime:setString(CC_SECTOA(_time))
            local _process = math.min(1, _time / self.v_processTotalTime)
            _process = math.max(0, _process)
            self.ui.m_sprBar:setScaleX(1 - _process)
            if _time < GlobalData:call("shared"):getProperty("freeSpdT") then
                self:showFree()
            end
        else
            self:stopProcess()
        end
    end
end

-- 关闭进度条
function CivFortress2MainCell2:stopProcess(  )
    Dprint("CivFortress2MainCell2:stopProcess")
    if self.v_scheduleProcess then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleProcess)
    end	
    self.ui.m_nodeProcess:setVisible(false)
    self.ui.m_nodeFree:setVisible(false)
end

--------------------------------------------------------
-- 显示免费按钮
function CivFortress2MainCell2:showFree(  )
    if (not self.ui.m_nodeFree:isVisible()) then
        self.ui.m_nodeFree:setVisible(true)
        self.ui.m_labelFree:setString(getLang(103672))    --103672=免费
        self.ui.m_nodeFreeParticle:removeAllChildren()
        for i=1,2 do
            local _particle = ParticleController:call("createParticle", "QueueGlow_"..i) 
            if _particle then 
                self.ui.m_nodeFreeParticle:addChild(_particle)
            end
        end
    end
end

-- 点击免费按钮
function CivFortress2MainCell2:onClickBtnFree(  )
    Dprint("CivFortress2MainCell2:onClickBtnFree", self.v_buildingInfo:getProperty('uuid'))
    if(FunBuildController:call("getInstance"):call("costCD", self.v_buildingItem, "", 0)) then
        self:stopProcess()
    end
end

--------------------------------------------------------
-- 显示收集资源
function CivFortress2MainCell2:showGather( )
    Dprint("CivFortress2MainCell2:showGather",self.v_buildingId)
    if self.ui.m_nodeProcess:isVisible() or self.ui.m_nodeFree:isVisible() then
        return
    end
    
    local _itemNum = tonumber(self.v_itemNum) or -1
    if self.v_data.unlock and _itemNum >= 0 then
        if self.v_buildingId then
            self.v_buildingInfo:setProperty('m_itemNum', 0)
            if self.v_scheduleGather then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleGather)
            end
            self.ui.m_nodeGather:setVisible(true)
            
            -- 图标
            local _resType = 0
            if self.v_buildingId == FUN_CIV_BUILD_CRYSTAL then
                _resType = WorldResourceType.CivCrystal
            elseif self.v_buildingId == FUN_CIV_BUILD_IRON then
                _resType = WorldResourceType.CivIron
            elseif self.v_buildingId == FUN_CIV_BUILD_STONE then
                _resType = WorldResourceType.CivStone
            end
            local _frameName = CCCommonUtilsForLua:call("getResourceIconByType", _resType)
            if _frameName then
                local _frame = CCLoadSprite:call("getSF", _frameName)
                if not _frame then
                    _frame = CCLoadSprite:call("getSF", "icon_wenhao.png")
                end
                if _frame then
                    self.ui.m_iconGather:setSpriteFrame(_frame)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_iconGather, 55, false)
                end
            end
        
            -- 播放动画
            self.ui.m_nodeGather:stopAllActions()
            local _rt0 = cc.RotateTo:create(0.01, 0)
            local _rt1 = cc.RotateBy:create(0.1, 15)
            local _rt2 = cc.RotateBy:create(0.1, -30)
            local _rt3 = cc.RotateBy:create(0.1, 22)
            local _rt4 = cc.RotateBy:create(0.1, -14)
            local _rt5 = cc.RotateBy:create(0.1, 7)
            local _dt = cc.DelayTime:create(3)
            local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
            self.ui.m_nodeGather:runAction(cc.RepeatForever:create(_seq))
        end
    end
end

-- 隐藏收集气泡
function CivFortress2MainCell2:hideGather( data )
    local _uuid = nil
    if data then 
        _uuid = tolua.cast(data,"CCString"):getCString()
    end
    Dprint("CivFortress2MainCell2:hideGather",_uuid, self.v_buildingUuid, self.v_itemNum)
    if (_uuid == 'all' or _uuid == self.v_buildingUuid) then
        self.ui.m_nodeGather:setVisible(false)
        local _itemNum = tonumber(self.v_itemNum) or -1
        if _itemNum >= 0 then
            if self.v_scheduleGather then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleGather)
            end
    
            local _offsetStamp = GlobalData:call("getWorldTime") - CivFortress2Controller:getResStamp( self.v_buildingItem )
            local _interval = tonumber(CivFortress2Controller.v_intervalForGather) or 100
            Dprint("CivFortress2MainCell2:hideGather _interval",_interval, _offsetStamp)
            if _offsetStamp >= _interval then
                self:showGather()
            else
                self.v_scheduleGather = self:getScheduler():scheduleScriptFunc(function(dt) self:showGather() end, _interval - _offsetStamp, false)
            end
        end
    end
end

-- 点击收集按钮
function CivFortress2MainCell2:onClickBtnGather(  )
    Dprint("CivFortress2MainCell2:onClickBtnGather", self.v_buildingUuid)
    CivFortress2Controller:setResStamp( self.v_buildingItem)
    self:hideGather(CCString:create('all'))

    CivFortress2Controller:reqGather(self.v_buildingUuid)
end

--------------------------------------------------------
-- 打开工具按钮
function CivFortress2MainCell2:showTool( )   

    Dprint("CivFortress2MainCell2:showTool",self.ui.m_nodeProcess:isVisible())
    CCSafeNotificationCenter:postNotification("CivFortress2MainCell2:postHideTool", CCString:create(self.v_buildingId))
   
    -- 详情
    self.ui.m_name2:setString(getLang('140236'))  --140236=详情
    if self.ui.m_nodeProcess:isVisible() then
        -- 计算金币
        local _tmpTime = self.v_buildingInfo:getProperty('updateTime') - LuaController:call("getWorldTime")
        local _gold = CCCommonUtilsForLua:call("getGoldByTime",_tmpTime);
        self.ui.m_labelGold:setString(_gold)
        self.ui.m_name1:setString(getLang('104903'))  --104903=加速

        -- 加速
        local _frame = CCLoadSprite:call("getSF", 'item200.png')
        if _frame then
            self.ui.m_btn3Icon:setVisible(true)
            self.ui.m_btn3Icon:setSpriteFrame(_frame)
        else
            self.ui.m_btn3Icon:setVisible(false)
        end
        self.ui.m_name3:setString(getLang('104903'))  --104903=加速

        self.ui.m_nodeBtn1:setVisible(true)
        self.ui.m_nodeBtn2:setPosition(cc.p(-105, 5))
        self.ui.m_nodeBtn3:setPosition(cc.p(105, 5))
    else
        -- 升级
        if self.v_buildingLevel < self.v_buildingInfo:getProperty('maxLv') then
            local _frame = CCLoadSprite:call("getSF", 'build_up_icon.png')
            if _frame then
                self.ui.m_btn3Icon:setVisible(true)
                self.ui.m_btn3Icon:setSpriteFrame(_frame)
            else
                self.ui.m_btn3Icon:setVisible(false)
            end
            self.ui.m_name3:setString(getLang('160004'))  --160004=升级
            self.ui.m_nodeBtn3:setPosition(cc.p(55, -11))
            self.ui.m_nodeBtn2:setPosition(cc.p(-55, -11))
        else
            self.ui.m_nodeBtn3:setVisible(false)
            self.ui.m_nodeBtn2:setPosition(cc.p(0, -11))
        end
        self.ui.m_nodeBtn1:setVisible(false)
    end   
    self.ui.m_nodeTool:setVisible(true)
    self.ui.m_nodeName:setVisible(true)
    self:animToolBtnShow(self.ui.m_nodeAnimBtn1, 0.02)
    self:animToolBtnShow(self.ui.m_nodeAnimBtn2, 0.03)
    self:animToolBtnShow(self.ui.m_nodeAnimBtn3, 0.01)
     Dprint("CivFortress2MainCell2:showTool tool_in", self.ui.m_nodeTool:isVisible())
    local _hide = cc.Hide:create()
    local _delay = cc.DelayTime:create(0.233)
    local _show = cc.Show:create()
    local _seq = cc.Sequence:create(_hide, _delay, _show)
    self.ui.m_toolBG:stopAllActions()
    self.ui.m_toolBG:runAction(_seq)
end

function CivFortress2MainCell2:animToolBtnShow( node,delayTime)

    node:setVisible(false)
    local _x = 0
    local _y = 0    
    local _place = cc.Place:create(cc.p(_x, _y+100))
    local _scaleInit = cc.ScaleTo:create(0, 0)
    local _delay = cc.DelayTime:create(delayTime)
    local _show = cc.Show:create()
    local _move = cc.MoveTo:create(0.167, cc.p(_x, _y))
    local _scale = cc.ScaleTo:create(0.167, 1)
    local _seq = cc.Sequence:create(_scaleInit, _place, _delay, _show, cc.Spawn:create(_move, _scale))
    node:stopAllActions()
    node:runAction(_seq)
end



function CivFortress2MainCell2:animToolBtnHide( node,delayTime )
    local _delay = cc.DelayTime:create(delayTime)
    local _scale = cc.ScaleTo:create(0.167, 0)
    local _seq = cc.Sequence:create(_delay, _scale)
    node:stopAllActions()
    node:runAction(_seq)
end

-- 点击金币加速
function CivFortress2MainCell2:onBtn1Click(  )
    Dprint("CivFortress2MainCell2:onBtn1Click")
    self:hideTool()

    local function cdQueueSelf(  )
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_CIV_FORTRESS)
		local queueinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid == QID_MAX then
			return
		end
		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		if tmpTime < 0 then
			return
		end
		local gold = CCCommonUtilsForLua:call("getGoldByTime", tmpTime)
		if gold <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
			QueueController:call("startCCDQueue", qid, "", false, 1, "", 1)
		else
			YesNoDialog:call("gotoPayTips")
		end
	end
    --102283=领主大人，只需花费少量金币即可完成当前队列！
	YesNoDialog:call("showTime", getLang("102283"), cc.CallFunc:create(cdQueueSelf), self.v_buildingInfo:getProperty('updateTime') - GlobalData:call("getWorldTime"), getLang("104903"))
end

-- 点击详情
function CivFortress2MainCell2:onBtn2Click(  )
    Dprint("CivFortress2MainCell2:onBtn2Click")
    self:hideTool()

    if self.v_buildingId == FUN_CIV_BUILD_MAIN then
        local view = Drequire("game.CivFortress2.CivFortress2DetailView"):create()
        PopupViewController:addPopupInView(view, false)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("openFunBuildView"), "name")
        Dprint("CivFortress2MainCell2:onBtn2Click itemId", self.v_buildingItem)
        dict:setObject(CCString:create(self.v_buildingItem), "buildingKey")
        LuaController:call("openPopViewInLua", dict)
    end
end

-- 点击升级/道具加速
function CivFortress2MainCell2:onBtn3Click(  )
    Dprint("CivFortress2MainCell2:onBtn3Click")
    self:hideTool()

    if self.ui.m_nodeProcess:isVisible() then
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_CIV_FORTRESS)
        -- 道具加速
        if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then--【Awen】新加速
            local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_Civ_City, self.v_buildingItem, qid)
            PopupViewController:call("addPopupInView", view)
        else
            local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_Civ_City, self.v_buildingItem, qid)
            PopupViewController:call("addPopupInView", view)
        end
    else
        local _maxLv = CCCommonUtilsForLua:call("getPropByIdGroup", "building_2nd", tostring(self.v_buildingId), "maxLv")
        _maxLv = tonumber(_maxLv) or 0
        Dprint("CivFortress2MainCell2:showTool _maxLv", _maxLv, self.v_buildingLevel, self.v_buildingId)
        if self.v_buildingLevel >= _maxLv then
            --102103=当前建筑已达到最大等级，无法继续升级！
            LuaController:flyHint("", "", getLang('102103'))
            return
        end
        -- 升级
        if self.v_buildingInfo then
            self:openBuildUpgradeView()
        end
    end
end

-- 打开建筑升级
function CivFortress2MainCell2:openBuildUpgradeView()
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=self.v_buildingItem, cityType=CityType.CityCivFortress, pos=-1}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BuildUpgradeView"), "name")
        dict:setObject(CCString:create(self.v_buildingItem), "buildId")
        dict:setObject(CCString:create(tostring(-1)), "pos")
        dict:setObject(CCString:create(tostring(CityType.CityCivFortress)), "cityType")
        LuaController:call("openPopViewInLua", dict)
    end
end

-- 隐藏工具按钮
function CivFortress2MainCell2:hideTool(  )
    Dprint("CivFortress2MainCell2:hideTool")
    -- self.ui.m_nodeTool:setVisible(false)
    self.ui.m_nodeName:setVisible(false)
    
    self:animToolBtnHide(self.ui.m_nodeAnimBtn1, 0.02)
    self:animToolBtnHide(self.ui.m_nodeAnimBtn2, 0.03)
    self:animToolBtnHide(self.ui.m_nodeAnimBtn3, 0.01)
    
    local _delay = cc.DelayTime:create(0.233)
    local _hide = cc.Hide:create()
    local _seq = cc.Sequence:create(_delay, _hide)
    self.ui.m_toolBG:stopAllActions()
    self.ui.m_toolBG:runAction(_seq)
end

-- 消息关闭工具按钮
function CivFortress2MainCell2:postHideTool( data )
    local _buildingId = tolua.cast(data,"CCString"):getCString()
    Dprint("CivFortress2MainCell2:postHideTool", _buildingId, self.v_buildingId)
    if self.v_buildingId ~= _buildingId then
        self:hideTool()
    end
end
--------------------------------------------------------

function CivFortress2MainCell2:onEnter(  )
    Dprint("CivFortress2MainCell2:onEnter")
    self.v_animManager = ccb["CivFortress2MainCell2"]["mAnimationManager"]
    self:refresh()
    registerScriptObserver(self, self.refresh, 'city_resources_update')
    registerScriptObserver(self, self.hideGather, 'CivFortress2MainCell2:hideGather')
    registerScriptObserver(self, self.postHideTool, 'CivFortress2MainCell2:postHideTool')
end

function CivFortress2MainCell2:onExit(  )
    unregisterScriptObserver(self, 'city_resources_update')
    unregisterScriptObserver(self, 'CivFortress2MainCell2:hideGather')
    unregisterScriptObserver(self, 'CivFortress2MainCell2:postHideTool')

    if self.v_scheduleProcess then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleProcess)
    end
    if self.v_scheduleGather then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleGather)
    end
end

function CivFortress2MainCell2:onTouchBegan(x, y)
    Dprint("CivFortress2MainCell2:onTouchBegan:isTouchInside(self.ui.m_bgArea, x, y)="..tostring(isTouchInside(self.ui.m_bgArea, x, y)))
    if isTouchInside(self.ui.m_bgArea, x, y) then
        return true
    end
    self:hideTool()
    return false
end

function CivFortress2MainCell2:onTouchMoved(x, y)
end

function CivFortress2MainCell2:onTouchEnded(x, y)
    Dprint("CivFortress2MainCell2:onTouchEnded", isTouchInside(self.ui.m_bgArea, x, y))
    if isTouchInside(self.ui.m_bgArea, x, y) then
        if self.v_data.unlock then  --已解锁
            if self.v_buildingInfo then   --已建造
                if self.ui.m_nodeGather:isVisible() then
                    self:onClickBtnGather()
                elseif self.ui.m_nodeFree:isVisible() then
                    self:onClickBtnFree()
                else
                    self:showTool()
                end
            else
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("openBuildListView"), "name")
                dict:setObject(CCString:create(CC_ITOA(CityType.CityCivFortress)), "cityType")
                dict:setObject(CCString:create(self.v_data.pos), "pos")
                LuaController:call("openPopViewInLua", dict)
            end
        else    --未解锁
            local _state = self:canUnlock()
            if _state == 0 then     -- 可解锁
                local view = Drequire("game.CivFortress2.CivFortress2UnlockDialog").create('unlock', self.v_data.tileId)
                PopupViewController:addPopupView(view, false)
            elseif _state == 1 then -- 前置建筑未解锁
                -- 310230=未达到解锁条件，请先解锁其他区域。
                LuaController:flyHint("", "", getLang('310230'))
            else
                -- 310218=文明堡垒达到{0}级可以解锁
                LuaController:flyHint("", "", getLang('310218', self.v_data.unlockLevel))
            end

        end
    end
end

return CivFortress2MainCell2
