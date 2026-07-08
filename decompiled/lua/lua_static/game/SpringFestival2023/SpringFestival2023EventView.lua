----春节主题页2023 事件界面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local  SpringFestival2023Ctl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()

local SpringFestival2023EventView = class("SpringFestival2023EventView",
    function ( )
        return PopupBaseView:create()
    end)

SpringFestival2023EventView.__index = SpringFestival2023EventView
function SpringFestival2023EventView:create()
    local config =  SpringFestival2023Ctl:getConfig()
    local ret = config:checkUseNewActCfg()
    local view = SpringFestival2023EventView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeSky_face")
    if ret and tonumber(ret) == 1 then
        utils.getExtendClass( "Template_ui" ):create(view,"RamadanThemeSkyEventView.ccbi",0,nil,true,{"onClickBtn","onClickSpecBtn","onCloseButtonClick"})
    else
        utils.getExtendClass( "Template_ui" ):create(view,"RamadanThemeSkyEventView.ccbi",0,nil,true,{"onClickBtn","onClickSpecBtn","onCloseButtonClick"})
        --utils.getExtendClass( "Template_ui" ):create(view,"SpringFestival2023EventView.ccbi",0,nil,true,{"onClickBtn"})
    end
    if view:initView() then
       return view
    end
end

function SpringFestival2023EventView:initView()
    registerTouchHandler(self)
    TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.SpringFestival2023.SpringFestival2023RewardCell", 0, 5, "FestivalActivitiesRewardCell")
    self.ui.m_lb2:setString(getLang("350405"))
   
    self.config =  SpringFestival2023Ctl:getConfig()
    local data = SpringFestival2023Ctl:getData()
    local taskData = data.taskObj
    local eventConfig = self.config:getEventConfig(data.eventId)
    local taskConfig = self.config:getTaskConfig(taskData.taskId)
    self.eventConfig = eventConfig
    self.taskConfig = taskConfig
    self.rewardId =  eventConfig.rewardId
    self.targetNum = taskConfig.target_num
    local para = self.config:getEventPara(eventConfig)
    self.ui.m_titleLabel:setString(getLang(eventConfig.eventTitle))
    self.ui.m_lbDesc:setString(getLang(eventConfig.eventDesc,para))
    self.ui.m_lbDesc:setVisible(true)
    self.ui.m_lbTask:setString(getLang(taskConfig.dialogId,taskConfig.target_num))
    self.ui.m_lbPro:setString(taskData.process.."/"..taskConfig.target_num)
    --任务是否完成
    --local isFinish =  tonumber(taskData.process) >=  tonumber(taskConfig.target_num)
    local isFinish = tonumber(taskData.state or 0) > 0
    self.isFinish = isFinish
    local btnTxt = not isFinish and "106228" or "137403"
    self.ui.m_lbBtn:setString(getLang(btnTxt))
    --事件结束时间明天0点，第二天后端会清除事件
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    utils.attachCDForLabel( self.ui.m_lbTime, tomorrowTime,nil,nil,nil,"52665625")
    self.ui.m_lbTask:setColor(isFinish and ccc3(0,255,0) or ccc3(255,255,255))
    self.ui.m_lbPro:setColor(isFinish and ccc3(0,255,0) or ccc3(255,255,255))
   
    self:getRewardBack()
    self:freshSpecialNode()
    self:addParticle()
    return true
end

function SpringFestival2023EventView:freshSpecialNode()
    local itemId = self.config:getSpecialItemId()
    local info = ToolController:call("getToolInfoForLua", atoi(itemId))
    if info then
        local num = info:call("getCNT")
        if num > 0 then
            self.ui.m_specItemNode:setVisible(true)
            self.ui.m_specItemNum:setString("X"..num)
        else
            self.ui.m_specItemNode:setVisible(false)
        end
    end
end

function SpringFestival2023EventView:getRewardBack()
	if not self.rewardId  or   self.rewardId  == "" then return end
    local rwdData = GlobalData:call("getCachedRewardData",  self.rewardId )
    rwdData = arrayToLuaTable(rwdData)  
    if  table.isNilOrEmpty(rwdData) and  not self.isReqReward then
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
        self.isReqReward = true
        return
    end
    local eventConfig =  self.eventConfig
    if not string.isNilOrEmpty(eventConfig.score) then
        local data = SpringFestival2023Ctl:getData()
        if data then
            if data.mulMark and tonumber(data.mulMark) == 1 then
                for k, v in pairs(rwdData) do
                    --v.double = 1
                    v.doubleEx = 1
                    if v.value and v.value.num then
                        v.value.num = tonumber(v.value.num) -- x2删除
                    end
                end
            end
            table.insert( rwdData, 1, {
                pic = "SpringFestival2023_BPScore.png",
                num = tonumber(eventConfig.score),
                name = getLang("9461785"),
                desc = getLang("9461785"),
                double = tonumber(data.mulMark)
            })
        end
    end 
    TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", rwdData)
end
function SpringFestival2023EventView:onClickBtn()
    if  self.isFinish then
        --领奖
        SpringFestival2023Ctl:reqEventReward(self.eventConfig.id)
        PopupViewController:call("removePopupView", self)
        return
    end
    --前往
    if self.eventConfig.isJumpUI == "1" then
       --跳转到其他界面，只关闭事件界面
       self:call("closeSelf")
    else
        PopupViewController:call("removeAllPopupView")
    end
   
    local goType = self.taskConfig.task_go_type
    local goItemId = self.taskConfig.task_go
    CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
    --CCCommonUtilsForLua.jumpToTarget("117", "happyHitBallNew")
end
function SpringFestival2023EventView:onEnter()
     
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
    gNotifierCenter:listen("msg_SpringFestival2023_useSpecItem", self.afterUseSpecItemRet, self)
end
function SpringFestival2023EventView:onExit( ... )
	-- body
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    gNotifierCenter:ignore("msg_SpringFestival2023_useSpecItem", self.afterUseSpecItemRet, self)	
    gNotifierCenter:ignore("msg_ThemeSky_AftherUseSpecItem", self.afterUseSpecItemRet, self)	
end

function SpringFestival2023EventView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function SpringFestival2023EventView:onTouchMoved(x, y)

end

function SpringFestival2023EventView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
        gNotifierCenter:trigger("msg_ThemeSky_AftherUseSpecItem")	
    end
end

function SpringFestival2023EventView:onClickSpecBtn()
    if self.isFinish then
        CCCommonUtilsForLua:call("flyHint","","",getLang("52665782"))
        return
    end
    local function useFunc()
        SpringFestival2023Ctl:reqEventUseSpecItem(self.eventConfig.id)
    end
    local YesNoDialog = Drequire('game.CommonPopup.YesNoDialog4')
    --local view = YesNoDialog.create(getLang("52665762"), getLang("52665780"), useFunc, {oneBtnOK = true})      
    local view = YesNoDialog.create(getLang("52665762"), getLang("52665780"), useFunc)       
    PopupViewController:addPopupView(view)
    --local warningTips = getLang('52665780')
    --    YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(useFunc), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function SpringFestival2023EventView:afterUseSpecItemRet()
    self:freshSpecialNode()
    local btnTxt = "137403"
    self.ui.m_lbBtn:setString(getLang(btnTxt))
    local data = SpringFestival2023Ctl:getData()
    local taskData = data.taskObj
    self.isFinish = tonumber(taskData.state or 0) > 0
    self.ui.m_lbTask:setColor(self.isFinish and ccc3(0,255,0) or ccc3(255,255,255))
    self.ui.m_lbPro:setColor(self.isFinish and ccc3(0,255,0) or ccc3(255,255,255))
    self.ui.m_lbPro:setString(self.targetNum.."/"..self.targetNum)
end

function SpringFestival2023EventView:onCloseButtonClick()
    self:call("closeSelf")
    gNotifierCenter:trigger("msg_ThemeSky_AftherUseSpecItem")	
end

function SpringFestival2023EventView:addParticle()
    if not self.eventConfig then return end
    --if self.eventConfig.eventTitle ~= "52665724" then return end
    local eventType = self.eventConfig.eventType
    if tonumber(eventType) == 2 or tonumber(eventType) == 3 then
        if self.ui.m_particleNode then
            self.ui.m_particleNode:removeAllChildren()
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local plistPath = rootPath .. "skinparticle/a10caihualiziz_kuai.plist"
            local particle = ParticleController:call("createParticleForLua", plistPath)
            if particle then
                self.ui.m_particleNode:addChild(particle)
            end
        end
    end
end

return SpringFestival2023EventView