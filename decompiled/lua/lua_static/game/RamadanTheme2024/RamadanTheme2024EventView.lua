--十周年斋月主题页 事件界面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local  RamadanTheme2024Ctl = require("game.RamadanTheme2024.RamadanTheme2024Ctl").getInstance()

local RamadanTheme2024EventView = class("RamadanTheme2024EventView",
    function ( )
        return PopupBaseView:create()
    end)

RamadanTheme2024EventView.__index = RamadanTheme2024EventView
function RamadanTheme2024EventView:create()
    local config =  RamadanTheme2024Ctl:getConfig()
    local ret = config:checkUseNewActCfg()
    local view = RamadanTheme2024EventView.new()
    --CCLoadSprite:call("loadDynamicResourceByName", "ThemeSky_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary10Years_face")
    if ret and tonumber(ret) == 1 then
        utils.getExtendClass( "Template_ui" ):create(view,"RamadanThemeSkyEventView.ccbi",0,nil,true,{"onClickBtn","onClickSpecBtn","onCloseButtonClick"})
    else
        utils.getExtendClass( "Template_ui" ):create(view,"RamadanTheme2024EventView.ccbi",0,nil,true,{"onClickBtn", "onCloseButtonClick","onClickSpecBtn"})
    end
    if view:initView() then
       return view
    end
end

function RamadanTheme2024EventView:initView()
    TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.RamadanTheme2024.RamadanTheme2024RewardCell", 0, 5, "FestivalActivitiesRewardCell")
    self.ui.m_lb2:setString(getLang("350405"))
   
    self.config =  RamadanTheme2024Ctl:getConfig()
    local data = RamadanTheme2024Ctl:getData()
    local taskData = data.taskObj
    local eventConfig = self.config:getEventConfig(data.eventId)
    local taskConfig = self.config:getTaskConfig(taskData.taskId)
    self.eventConfig = eventConfig
    self.taskConfig = taskConfig
    self.rewardId =  eventConfig.rewardId
    self.targetNum = taskConfig.target_num
    local para = self.config:getEventPara(eventConfig)
    -- self.ui.m_lbDesc:setString(getLang(eventConfig.eventDesc,para))
    self:initEventDesc(getLang(eventConfig.eventDesc,para))
    self:freshBtnState(taskConfig)
    self.ui.m_titleLabel:setString(getLang(eventConfig.eventTitle))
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
    self:addParticle()
    
    self:getRewardBack()
    self:freshSpecialNode()
    return true
end

function RamadanTheme2024EventView:freshBtnState(config)
    local ret = self.config:checkUseNewActCfg()
    if ret and tonumber(ret) == 1 and config.activityId == "57716" then
        CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_specBtn, "item_skip.png")
    end
end

function RamadanTheme2024EventView:freshSpecialNode()
    local ret = self.config:checkUseNewActCfg()
    if ret and tonumber(ret) == 1 then
        self.ui.m_specItemNode:setVisible(true)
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
end

function RamadanTheme2024EventView:initEventDesc(content)
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", 20, cc.size(0.0,0))
    ContentLabel:setPosition(cc.p(0,0))
    ContentLabel:setAnchorPoint(cc.p(0, 0))
    ContentLabel:setColor(cc.c3b(184,172,132))
    ContentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    ContentLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    ContentLabel:setDimensions(self.ui.m_infoList:getContentSize().width, 0)
    if ContentLabel:getContentSize().height > self.ui.m_infoList:getContentSize().height then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.ui.m_infoList:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.ui.m_infoList:addChild(scrollView);
            local mainNode = cc.Node:create();
            scrollView:addChild(mainNode);
            mainNode:addChild(ContentLabel)
            mainNode:setPosition(cc.p(0, 0))
            scrollView:setContentSize(ContentLabel:getContentSize())
            scrollView:setContentOffset(CCPoint(0, self.ui.m_infoList:getContentSize().height - ContentLabel:getContentSize().height))
            scrollView:setTouchEnabled(true)
        end
    else
        ContentLabel:setAnchorPoint(cc.p(0.5, 0.5))
        if ContentLabel:getContentSize().height < 30 then
            ContentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        end
        ContentLabel:setPositionX(self.ui.m_infoList:getContentSize().width / 2)
        ContentLabel:setPositionY(self.ui.m_infoList:getContentSize().height / 2)
        self.ui.m_infoList:addChild(ContentLabel)
    end 
end

function RamadanTheme2024EventView:getRewardBack()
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
        local data = RamadanTheme2024Ctl:getData()
        if data and data.mulMark and tonumber(data.mulMark) == 1 then
            for k,v in pairs (rwdData) do
                v.doubleEx = 1
                if v.value and v.value.num then
                    v.value.num = tonumber(v.value.num)
                end
            end
        end
        table.insert( rwdData, 1, {
            pic = "RamadanTheme2024_BPScore.png",
            num = tonumber(eventConfig.score),
            name = getLang("9461785"),
            desc = getLang("9461785"),
            double = tonumber(data.mulMark),
            doubleIcon = "mul2Tips.png"
        })

    end 
    TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", rwdData)
end

function RamadanTheme2024EventView:addParticle()
    if not self.eventConfig then return end
    if self.eventConfig.eventTitle ~= "52665724" then return end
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

function RamadanTheme2024EventView:onClickBtn()
    if  self.isFinish then
        --领奖
        RamadanTheme2024Ctl:reqEventReward(self.eventConfig.id)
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
end

function RamadanTheme2024EventView:onEnter()
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
    gNotifierCenter:listen("msg_ramadanfestival2024_useSpecItem", self.afterUseSpecItemRet, self)
end

function RamadanTheme2024EventView:onExit( ... )
	-- body
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")	
    gNotifierCenter:ignore("msg_ramadanfestival2024_useSpecItem", self.afterUseSpecItemRet, self)
end

function RamadanTheme2024EventView:onCloseButtonClick()
    self:call("closeSelf")
end

function RamadanTheme2024EventView:onClickSpecBtn()
    if self.isFinish then
        CCCommonUtilsForLua:call("flyHint","","",getLang("52665782"))
        return
    end
    local function useFunc()
        RamadanTheme2024Ctl:reqEventUseSpecItem(self.eventConfig.id)
    end
    YesNoDialogExp(getLang("52665762"),  getLang("52665780"), useFunc, {oneBtnOK = true})

    -- local YesNoDialog = Drequire('game.CommonPopup.YesNoDialog4')  
    -- local view = YesNoDialog.create(getLang("52665762"), getLang("52665780"), useFunc)       
    -- PopupViewController:addPopupView(view)
end

function RamadanTheme2024EventView:afterUseSpecItemRet()
    self:freshSpecialNode()
    local btnTxt = "137403"
    self.ui.m_lbBtn:setString(getLang(btnTxt))
    local data = RamadanTheme2024Ctl:getData()
    local taskData = data.taskObj
    self.isFinish = tonumber(taskData.state or 0) > 0
    self.ui.m_lbTask:setColor(self.isFinish and ccc3(0,255,0) or ccc3(255,255,255))
    self.ui.m_lbPro:setColor(self.isFinish and ccc3(0,255,0) or ccc3(255,255,255))
    self.ui.m_lbPro:setString(self.targetNum.."/"..self.targetNum)
end

return RamadanTheme2024EventView