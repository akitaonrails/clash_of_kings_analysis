-- @Author: tangwen
-- @Desc:   每周回馈管理类
-- @Note:   None
local superClass = require("game.controller.KpiActMgr")
local integrateSkinActMgr = class("integrateSkinActMgr",superClass)

local _instance = nil
function integrateSkinActMgr.getInstance()
    if _instance == nil then
        _instance = integrateSkinActMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateSkinActMgr:ctor()
    superClass.ctor(self,"57548","Skin_act_face","skin_activity_mall")
    self:reset()
    CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes)
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
    require("game.controller.DynamicTextureQueryMgr").getInstance():getReadyEvent():add(self.onIconReay,self)
end

function integrateSkinActMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_hadUnsetFirst = nil
    self.m_uiIconFlag = nil
end

function integrateSkinActMgr:purge(  )
    self:reset()
end

function integrateSkinActMgr:isOpen()
    local actOpenFlag = CCCommonUtilsForLua:isFunOpenByKey("skin_activity_mall") and (not isCrossServerNow()) and ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
    repeat
        if not actOpenFlag then
            self:tryDestroyIcon()
            break
        end

        if not self:mainUIIconOpen() then
            self:tryDestroyIcon()
            break
        end
        
        local icon_name = self:getEntryIcon(true)
        if string.isNilOrEmpty(icon_name) then
            break
        end
        require("game.controller.DynamicTextureQueryMgr").getInstance():query(icon_name,self.m_dynRes)
    until true

    return actOpenFlag
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateSkinActMgr:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("skin_activity_mall_new") then
        return false
    end
    return self:isOpen()
end

function integrateSkinActMgr:getActEndTime(  )
    local flag = self:isOpen()
    if flag then
        local et = ActivityController.getInstance():getActRangeTime(self:getActId())
        return et
    end
end

function integrateSkinActMgr:getLocalKey(  )
    return "weekreturnkey"
end

function integrateSkinActMgr:hasFirstOpenFlag(  )
    local t_key = self:getLocalKey()
    local sv = utils.accessLocal(t_key,nil,'')
    if not string.isNilOrEmpty(sv) then
        local svn = tonumber(sv)
        local timeNow = utils.timeNow()
        return svn < timeNow
    end
    return true
end

function integrateSkinActMgr:unsetFirstFlag(  )
    local t_key = self:getLocalKey()
    local et = self:getActEndTime()
    if et and not self.m_hadUnsetFirst then
        self.m_hadUnsetFirst = true
        utils.accessLocal(t_key,tostring(et))
        self:tryUpdateTipCount()
    end
end

function integrateSkinActMgr:tryUpdateTipCount(  )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateSkinAct"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateSkinActMgr:findOutRewardNum( taskArray )
    if self:hasFirstOpenFlag() then
        return 1
    end

    taskArray = taskArray or (self.m_curData and self.m_curData.taskArray)
    if table.isNilOrEmpty(taskArray) then
        return 0
    end

    local can_rewards = table.findAll(taskArray,function ( cur )
        return cur.rewarded == '0' and (tonumber(cur.targetNum) <= tonumber(cur.process))
    end)
    return #can_rewards
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateSkinActMgr:getTipsCount()
    if self.m_in_requesting then
        return 0
    end
    if true then
        return 0
    end
    if self.m_curData then
        return self:findOutRewardNum(self.m_curData.taskArray)
    else
        self.m_in_requesting = true
        utils.requestServer('weeklypurchase.data',nil,nil,function ( tbl )
            self.m_curData = tbl
            self.m_in_requesting = false
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
        end)
    end
    return 0
end
function integrateSkinActMgr:showPopView()
    if not self:isOpen() then
        return
    end
    if  CCCommonUtilsForLua:isFunOpenByKey("skin_activity_mall_new") then
        --展示界面
        local viewPath = 'game.WelfareIntegrate.integrateSkinAct.integrateSkinActNewView'
        if CCCommonUtilsForLua:isFunOpenByKey("skin_activity_mall_return") then
            --皮肤返厂
            viewPath = 'game.WelfareIntegrate.integrateSkinAct.integrateSkinActReturnNewView'
        end
        local view = Drequire(viewPath):create()
        PopupViewController:addPopupInView(view)
        --展示城堡外显大厅
        local key = "LOCAL_SKIN_HALL"
        local startTime = self:getActivityStartTime()
        if startTime ~= cc.UserDefault:getInstance():getIntegerForKey(key, 0) then
            cc.UserDefault:getInstance():setIntegerForKey(key, startTime) 
            local view = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinHall"):create(true)
            PopupViewController:addPopupView(view)
        end

     else
         self:showIntegrateView()
     end
 end

-- 必须实现的函数，创建对应页面
function integrateSkinActMgr:createView(viewSize)
    local viewPath = 'game.WelfareIntegrate.integrateSkinAct.integrateSkinActView'
    if CCCommonUtilsForLua:isFunOpenByKey("skin_activity_mall_return") then
        viewPath = 'game.WelfareIntegrate.integrateSkinAct.integrateSkinActReturnView'
    end
    local view = Drequire(viewPath):create(nil,viewSize)
    return view
end

-- 必须实现的函数
function integrateSkinActMgr:getObjName()
    -- return getLang("9461366")
    local ld = self:getLocalData()
    return ld and ld.act_name and getLang(ld.act_name) or getLang("9461411")
end

-- 必须实现的函数
function integrateSkinActMgr:getObjIcon()
    local ld = self:getLocalData()
    local pic = ld and not string.isNilOrEmpty( ld.active_icon ) and ld.active_icon .. ".png" or nil
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

function integrateSkinActMgr:getEntryIcon(icon_name_only)
    local ld = self:getLocalData()
    local icon_name = ld and not string.isNilOrEmpty( ld.act_icon ) and ld.act_icon .. ".png" or nil
    if icon_name_only then
        return icon_name
    end
    if icon_name then
        return utils.getSafeSprite( icon_name, 'Ativity_iconLogo_12.png' )
    end
    return self:getObjIcon()
end

function integrateSkinActMgr:getInfoEvent(  )
    local infoEvent = self.m_infoEvent
    if not infoEvent then
        infoEvent = utils.getEventClass():create()
        self.m_infoEvent = infoEvent
    end
    return infoEvent
end

function integrateSkinActMgr:tryCleanEntry()
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function integrateSkinActMgr:onPaymentBack(  )
    if not self:isOpen() then
        return
    end
    self:tryCleanEntry()
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
        self:tryCleanEntry()
        self.m_curData = nil
        self:getTipsCount()
    end, 0.5, false)
end

function integrateSkinActMgr:getLocalData(  )
    local localData = self.m_localData
    if not localData then
        localData = CCCommonUtilsForLua:getGroupByKey("skin_act_items")
        self.m_localData = localData
    end

    if localData then
        local keys = table.keys(localData)
        table.sort( keys,function ( f,s )
            return tonumber(f) < tonumber(s)
        end )

        local id = keys[#keys]
        return localData[id],id
    end
end

function integrateSkinActMgr:isMysteryId( mId )
    local ld = self:getLocalData()
    if not ld then
        return mId == "36001594"
    end

    return string.find(ld.mysteryIds,mId)
end

function integrateSkinActMgr:isPermanentSkin( itemId,status_data )
    local ld = self:getLocalData()
    if not ld then
        return AvatarController:getInstance():isPermanentSkin(itemId,status_data)
    end
    return string.find(ld.foreverSkinIds,itemId)
end

-- for chat

function integrateSkinActMgr:getChatShareKey(  )
    return "SkinActMsg"
end

function integrateSkinActMgr:sendToChat( itemName, where )
    local chat_sdr = nil 
    local libao_ld = {chatinfo="9461427"}
    local act_name = self:getObjName()
    chat_sdr = utils.getExtendClass('chatPusher',true):create(
        self:getChatShareKey(),
        libao_ld.chatinfo or '',
        {
            { 
                content = act_name,
                contentType = 1,
                color = "#ff0000",
            },
            { 
                content = itemName,
                contentType = 1,
                color = "#ffff00",
            }
        },
        {tonumber(libao_ld.chatcd or '30'),
        where == "alliance" and "9900343" or "9900344",
        "ecgnc_background_chat_bubble_business_travel_blessing","9461411"}
    )
	chat_sdr:send(nil,where,getLang("9461447"))
end

--2019新版聊天消息回调
function integrateSkinActMgr:handleClickMessage( pData )
    local shareKey = pData.key
    local itemId = pData.itemId
    if shareKey and itemId then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            if shareKey == self:getChatShareKey() then
                self:showPopView()
            end
        end
    end
end

--老版聊天消息回调
function integrateSkinActMgr:touchShareMsg(shareKey, param)

end

function integrateSkinActMgr:showIntegrateView()
    local params = {}
    params.firstViewKey = "integrateSkinActView"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

function integrateSkinActMgr:mainUIIconOpen()
    if self.m_uiIconFlag then
        return self.m_uiIconFlag
    end

    self.m_uiIconFlag = CCCommonUtilsForLua:isFunOpenByKey("skinact_mainui_icon")
    return self.m_uiIconFlag
end

function integrateSkinActMgr:getIconConfig(  )
	return { iconName = "game.WelfareIntegrate.integrateSkinAct.integrateSkinActIcon",  iconType = 6, order = 10000 }
end

function integrateSkinActMgr:tryCreateIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "create"})
end

function integrateSkinActMgr:tryShowIcon( isShow )
   UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
   visible=isShow}) 
end

function integrateSkinActMgr:tryDestroyIcon(  )
   UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function integrateSkinActMgr:onIconReay( iconName,dynResName )
    if iconName == self:getEntryIcon(true) and dynResName == self.m_dynRes then
        self:tryCreateIcon()
    end
end

function integrateSkinActMgr:accessToplineWorldPosition( wp )
    if wp then
        self.m_topline_wp = wp
    end
    return self.m_topline_wp
end

function integrateSkinActMgr:getActivityStartTime()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("startTime"))
        return endAt
    end
    return 0
end

return integrateSkinActMgr

