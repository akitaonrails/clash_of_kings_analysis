local PropaPopupController = class("PropaPopupController")

local PropaPopupInstance = PropaPopupInstance or nil

--弹窗cd 5分钟
local ProPaCdTime = 300

--------------cmd start----------------
local TanChuangConfirmCmd = class("TanChuangConfirmCmd", LuaCommandBase)

function TanChuangConfirmCmd:create(id)
    local ret = TanChuangConfirmCmd.new()
	ret:initWithName("tanchuang.confirm")
	ret:putParam("tanchuangId",CCString:create(id))
    return ret
end

function TanChuangConfirmCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict, false)
    if type(flag) == "boolean" then return flag end

    return true
end
--------------cmd end----------------

local PopupType = 
{
    Static = 1,
    Dynamic = 2,
    StaticMulti = 3,
    Avatar = 4,
}

function PropaPopupController.getInstance()
    if PropaPopupInstance == nil then
        PropaPopupInstance = PropaPopupController.new()
    end

    return PropaPopupInstance
end

function PropaPopupController:ctor()
    self.popups = {}
    self.showPropa = false
    self.popupMap = {}
    self.cdTime = 0
    self.m_multiArr = {}

    self.forbiddenPopup = CCUserDefault:sharedUserDefault():getBoolForKey("UpdirectForbiddenPopup", false)
    CCUserDefault:sharedUserDefault():setBoolForKey("UpdirectForbiddenPopup", false)
    CCUserDefault:sharedUserDefault():flush()
    
    registerScriptObserver(self, self.next, "PropaPopupController:next")
    registerScriptObserver(self, self.close, "PropaPopupController:close")
end

local drr_name = "%s_face"

function PropaPopupController:initData(dict)
    if dict == nil then return end
	local tanchuang = dict:objectForKey("tanchuang")
	if tanchuang then
        local tanchuangArray = tanchuang:objectForKey("tanchuangArray")
        if tanchuangArray then
            local tanchuangArr = arrayToLuaTable(tanchuangArray)

            for _, res in ipairs(tanchuangArr) do
                local md5 = res.md5Android
                if isIOS() or isWindows() then
                    md5 = res.md5IOS
                end

                local solts = splitString(md5, ";")
                --皮肤资源
                if #solts == 2 then
                    DynamicResourceController2:call("initAvatarResource", solts[1], solts[2])
                else
                    --下载资源
                    local name = string.format(drr_name, res.tanchuangId)
                    DynamicResourceController2:call("initFunPackResource", name, md5)
                end
            end
        end
	end
end

function PropaPopupController:next()
    self.showPropa = false
    self:deQueue()
end

function PropaPopupController:close()
    self.showPropa = false
end

function PropaPopupController:stashOneData( pData )
    if self.m_multiArr then
        table.insertUnique(self.m_multiArr,pData,function ( cur )
            return cur.id == pData.id
        end)
    end
end

function PropaPopupController:unStashAllData(  )
    if not table.isNilOrEmpty(self.m_multiArr) then
        self:enQueue(self.m_multiArr,true)
    end

    -- modify by tangwen 逻辑改为在登录事件确定后触发弹框
    if self.showPropa == false then
        -- local curView = PopupViewController:call("getCurrentPopupView")
        -- if false and curView then

        --     local oldCleanFunc = curView.onCleanup or function (  )
                
        --     end
        --     local newCleanFunc = handler(curView,function (  )
        --         oldCleanFunc(curView)
        --         self:deQueue(self.popups)
        --     end)

        --     curView.onCleanup = newCleanFunc
        -- else
        self:deQueue()
        -- end
        
    end
end

function PropaPopupController:_findPrioty( pData )
    if self:getPData(pData,"type") == tostring(PopupType.StaticMulti) then
        local r = table.findUltimate(pData,function ( cur )
            return tonumber(cur.popValue or "0")
        end,true)

        if r then
            return r
        end
    end

    return tonumber(pData.popValue or "0")
end

function PropaPopupController:enQueue(pData,noStash)
    
    self:tryListenTrigger()
    if not noStash and pData and self:getPData(pData,"type") == tostring(PopupType.StaticMulti) then
        self:stashOneData(pData)
        return
    end

    if pData and self:hasPropaShow(pData) == false then
        
        -- self.popups[#self.popups + 1] = pData 
        table.insertWithSort(self.popups,pData,function ( f,s )
            return self:_findPrioty(f) > self:_findPrioty(s)
        end)
    end

    -- del old
    -- if self.showPropa == false then 
    --     self:deQueue() 
    -- end
end


--过滤已经弹过的弹窗
function PropaPopupController:hasPropaShow(pData)
    if self.popupMap[tostring(self:getPData(pData,"id"))] then
        return true
    else 
        return false
    end
end

function PropaPopupController:deQueue()
    --新手引导不弹
    --主场景并且没有打开页面才弹出
    --跨服战场不弹出
    --直升进入游戏不弹出

    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then return end
    -- if PopupViewController:call("getCurrViewCount") > 0 then return end
    if isCrossServerNow() then return end
    
    --账号被锁定不弹
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isLocked = playerInfo:getProperty("AccountLocked")
    if isLocked == 1 then return end

    if self.forbiddenPopup == true then return end
    -- 正在预览不首弹
	local preview = cc.UserDefault:getInstance():getBoolForKey("citystyle_preview", false)
	if preview then return end

    --cd时间没到不弹
    local now = GlobalData:call("getTimeStamp")
    if now < self.cdTime then return end
    
    if #self.popups > 0 and self.showPropa == false then
        
        local pData = table.remove(self.popups, 1)
        -- local name = string.format(drr_name, self:getPData(pData,"id"))
        -- if DynamicResourceController2:call("checkDynamicResource", name) then
        if self:checkDyResReady(pData) then
            
            self:showPopup(pData)
        else
            
            self:next()
        end
    end
end

function PropaPopupController:checkDyResReady( pData )
    local one_data = #pData == 0
    local r = {}
    if one_data then
        table.insert(r,self:getPData(pData,"id"))
    else
        for i,v in ipairs(pData) do
            table.insert(r,self:getPData(pData,"id"))
        end
    end

    if not table.isNilOrEmpty(r) then
        local flag = true
        local res_not_ready = {}
        for k,v in ipairs(r) do
            if atoi(pData.type) == PopupType.Avatar then
                local solts = splitString(pData.pic, "|")
                if #solts > 0 then
                    local configName = solts[1]
                    local dPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
                    local path = dPath .. "skinparticle/".. configName ..".config"
                    if cc.FileUtils:getInstance():isFileExist(path) == false then
                        flag = false
                    end
                else
                    flag = false
                end
            else
                local name = string.format(drr_name, v)
                if DynamicResourceController2:call("checkDynamicResource", name) == false then
                    flag = false 
                end
            end

            if not flag then
                table.insert(res_not_ready, name)
            end
        end

        if not table.isNilOrEmpty(res_not_ready) then
            utils.flyHint("multiactpopup res not ready " .. table.concat(res_not_ready,','))
        end

        if flag then
            return true
        end
    end

    return false
end

function PropaPopupController:getPData( pData,key )
    local one_data = #pData == 0
    return one_data and pData[key] or pData[1][key]
end

function PropaPopupController:showPopup(pData)
    if table.isNilOrEmpty(pData) then
        return
    end

    local popType = atoi(self:getPData(pData,"type"))
    local popupId = tostring(self:getPData(pData,"id"))
    local popupFile = "game.PropaPopup.PropaPopupStaticView"
    if popType == PopupType.Static then
        popupFile = "game.PropaPopup.PropaPopupStaticView"
    elseif popType == PopupType.Dynamic then
        popupFile = "game.PropaPopup.PropaPopupDynamicView"
    elseif popType == PopupType.StaticMulti then
        popupFile = "game.PropaPopup.PropaPopupStaticMultiView"
    elseif popType == PopupType.Avatar then
        popupFile = "game.PropaPopup.PropaPopupAvatarView"
    end
    
    local popup = Drequire(popupFile):create(pData)
    if popup then
        --应小旋要求，弹宣传弹窗不关闭其他首弹
        -- require("game.ServerUpdate.ServerUpdateController").getInstance():revertResp()
        -- PopupViewController:call("removeAllPopupView")
        PopupViewController:addPopupView(popup)
        
        self.cdTime = GlobalData:call("getTimeStamp") + ProPaCdTime
        self.popupMap[popupId] = true
        self.showPropa = true
    else
        self.showPropa = false
    end
end

function PropaPopupController:confirmPopup(id)
    local cmd = TanChuangConfirmCmd:create(id)
    cmd:send()
end

function PropaPopupController:purge()
    
    unregisterScriptObserver(self, "PropaPopupController:next")
    unregisterScriptObserver(self, "PropaPopupController:close")

    if self.m_hadListen then
        
        local ev = TriggerEventUtils.getTriggerEvent()
        if ev then
            
            ev:remove(self.onEventTrigger,self)
        end
    end

    PropaPopupInstance = nil
end

function PropaPopupController:tryListenTrigger(  )
    if not self.m_hadListen then
        self.m_hadListen = true
        TriggerEventUtils.getTriggerEvent():add(self.onEventTrigger,self)
    end
end

function PropaPopupController:onEventTrigger( event_type )
    -- 参考 TriggerActivityCmd 类型定义
    -- 59 登录游戏初始化结束
    if event_type == 59 then
        self:unStashAllData()
    end
end

return PropaPopupController