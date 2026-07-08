---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 入口报名条件视图
---------------------------------------------------------------------------------------------
local PveEntranceView = class("PveEntranceView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
-- 入口阶段
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "PveEntrance_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES2Monster2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4Monster_face")
    utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceView.ccbi",0,nil,true,{
        'onClickBtnFaq', 'onClickRank', 'onClickPveTask', 'onClickSignUp'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveEntranceView:initView()
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    gNotifierCenter:listen(PveEntranceEvents.ON_ENTRANCE_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEntranceEvents.ON_TASK_REWARD_BACK, self.refreshTask, self)
    registerScriptObserver(self, self.refreshData, 'hero_info_refresh')
    --self.ui.m_rwdNode:setVisible(false)
    self:initStaticTxt()
    -- pve_stage_desc	以下分别是k1-k5
    -- 阶段名|阶段名|阶段名|阶段名	
    -- 准备期页签;描述|准备期标题;描述	
    -- 活动期页签;描述|	
    -- 结算期页签;描述|	
    -- 休息期页签;描述|
    self.m_stageConfig = PVEMapCtl:getPVEConfig():getSettingConfig("pve_stage_desc")
    self.m_stageNameTbl = string.split(self.m_stageConfig.k1,'|')  
    self.bgHeight = self.ui.m_bgSpr:getPositionY()      
    self.ui.m_timeActTxt2:setString(getLang("170948", ""))
    self.ui.m_sprSeason:setSpriteFrame(utils.getSafeSpriteFrame("PVE_Entrance_S4.png", "blankFrame.png"))
    self:initTableView()
    -- self:refreshView()
    self.m_commond:reqData()
    return true
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化静态文字
---------------------------------------------------------------------------------------------
function PveEntranceView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_rankLbl, getLang('52630590')},
        {self.ui.m_rwdLbl, getLang('107500')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        -- 52630588=报名
        -- {self.ui.m_btnSignUp, getLang('52630588')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveEntranceView:refreshView()
    local data = self.m_query:getData()
    if not data then
        return
    end

    local guid_id = {"54073540","54073541","54073542"}
    if data.stage and tonumber(data.stage) > 0 then
        local id = guid_id[tonumber(data.stage)]
        LuaScriptGuideController:getInstance():push(id)
    end
    self.ui.m_openSigupTxt:setString('')
    self.m_data = data
    local curStatus = atoi(data.status)
    -- 休息期特殊处理
    curStatus = curStatus == 0 and 4 or curStatus
    self.m_curStatus = curStatus
    self.ui.m_stageTxt:setString(getLang(self.m_stageNameTbl[curStatus]))
    self.ui.m_sprStateBg1:setVisible(curStatus == PveStage.WAITING_STAGE)
    self.ui.m_sprStateBg2:setVisible(curStatus == PveStage.MATCHING_STAGE)
    self.ui.m_sprStateBg3:setVisible(curStatus == PveStage.AWARD_STAGE or curStatus == PveStage.CLOSE_STATE)
    local taskConfig = PVEMapCtl:getPVEConfig():getSettingConfig("pve_season_task")
    if taskConfig and taskConfig.k1 == '1' and data.entered == "1" then
        self.ui.m_rwdNode:setVisible(true)
    else
        self.ui.m_rwdNode:setVisible(false)
    end
    
    if curStatus == PveStage.WAITING_STAGE then
        self.ui.m_stageTxt:setColor(cc.c3b(220, 20, 60))
        self:parseTabSetting(self.m_stageConfig.k2)
        self:setSwitch()
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630609'))
        self.ui.m_btnSignUp:setEnabled(false)
        -- if data.isSignUp == '1' then
        --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630590'))
        -- else
        --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630588'))
        -- end
    elseif curStatus == PveStage.MATCHING_STAGE then
        self.ui.m_stageTxt:setColor(cc.c3b(93, 207, 0))
        self.ui.m_bgSpr:setPositionY(self.bgHeight+120)
        self:parseTabSetting(self.m_stageConfig.k3)
        self:setSwitch()
        local cellData = {}
        if data.isJoin == '0' then
            -- cellType:1-->已用位置,2-->基础战斗力,3-->士兵数量,4-->祝福值
            for i = 2, 4 do
                -- 进榜单了就不显示战斗力需求了
                -- if not (data.isInRankAndNotInvalid == '1' and i == 2) then 
                    table.insert(cellData,{
                        cellType = i,
                        showLine = i ~= 4,
                    })
                -- end
            end
        else
            table.insert(cellData,{
                cellType = 4,
            })
        end
        self:setTableViewDataSource('m_listView', cellData)
        -- 52630609=进入
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630609'))
        self.ui.m_btnSignUp:setEnabled(self.m_query:checkCanEnter())
        local rankInvalidTime = tonumber(self.m_data.rankInvalidTime or 0) / 1000
        if rankInvalidTime <= getTimeStamp() then
            self.ui.m_rankNode:setVisible(false)
            self.ui.m_rwdNode:setPositionY(self.ui.m_rankNode:getPositionY())
        end
    elseif curStatus == PveStage.AWARD_STAGE then
        self.ui.m_stageTxt:setColor(cc.c3b(255, 232, 6))
        self:parseTabSetting(self.m_stageConfig.k4)
        self:setSwitch()
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630609'))
        self.ui.m_btnSignUp:setEnabled(false)
        self.ui.m_rankNode:setVisible(false)
    else
        self.ui.m_stageTxt:setColor(cc.c3b(255, 232, 6))
        self:parseTabSetting(self.m_stageConfig.k5)
        self:setSwitch()
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSignUp, getLang('52630609'))
        self.ui.m_btnSignUp:setEnabled(false)
        self.ui.m_rankNode:setVisible(false)
    end
    self:updateTimer()

    local picBg = {"Entrance_PVE_bg_001.png",
                    "Entrance_PVE_bg_002.png",
                    "Entrance_PVE_bg_003.png",
                    "Entrance_PVE_bg_003.png"
                    }
    self.ui.m_bgSpr:setSpriteFrame(utils.getSafeSpriteFrame(picBg[curStatus] or "Entrance_PVE_bg_001.png", "Entrance_PVE_bg_001.png")) 
    self.ui.m_bgSpr:setVisible(true)

    if PVEDataCtl:getPveGameItemIdFun() then
        self.ui.m_rankNode:setVisible(true)
        self.ui.m_rankLbl:setString(getLang("52631200"))
        self.ui.m_rankNode:setPositionY(self.ui.m_rwdNode:getPositionY() - 100)
    end
end
---------------------------------------------------------------------------------------------
-- refreshTask -- 刷新任务数据
---------------------------------------------------------------------------------------------
function PveEntranceView:refreshTask()
    --local data = self.m_data
    --if not table.isNilOrEmpty(data.tasks) and self.m_curStatus ~= 4 then
        --self.ui.m_rwdNode:setVisible(true)
        --self.ui.m_redSpr:setVisible(self.m_query:checkTaskCanGet())
    --end
    self.ui.m_redSpr:setVisible(false)
    local taskQuery = PveTaskMgr.getInstance():getTaskQuery() 
    self.ui.m_redSpr:setVisible(taskQuery:checkRedDot())
end
---------------------------------------------------------------------------------------------
-- parseTabSetting -- 解析本地tab设置
---------------------------------------------------------------------------------------------
function PveEntranceView:parseTabSetting(tab_config)
    self.m_tabNameTbl = {}
    self.m_tabDesTbl = {}
    local tab_seting = string.splitNSep(tab_config,'|;')
    for _,v in ipairs(tab_seting) do
        table.insert(self.m_tabNameTbl,getLang(v[1]))
        if self.m_curStatus == PveStage.WAITING_STAGE then
            table.insert(self.m_tabDesTbl,getLang(v[2], self.m_data.enterInRankNum))
        else
            table.insert(self.m_tabDesTbl,getLang(v[2]))
        end
    end
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveEntranceView:setSwitch()
    self.m_curIdx = 1
    self.ui.m_switchroot:removeAllChildren()
    local names = self.m_tabNameTbl
    if #names > 1 then
        self.ui.m_desTittle:setString('')
        local sw = 640
        local bw = sw / #names
        bw = bw > 200 and bw or 200
        local touchGroup = Drequire("utils.switchBtnGroup").create({
            btn_names = names, 
            size_cfg = {sw,60,bw},
            parKey = "PveEntranceView",
            fc_cfg = {cc.c3b(251, 235, 187), 22}
        }, handler(self,self.toggleIdx))
        local btns = touchGroup:getBtns()
        for _,btn in ipairs(btns) do
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_lanyeqian_xiao.png"), CCControlStateNormal)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_lanyeqian_xiao.png"), CCControlStateHighlighted)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_chengyeqian_xiao.png"), CCControlStateDisabled)
        end
        self.ui.m_switchroot:addChild(touchGroup)
    else
        self.ui.m_desTittle:setString(names[1])
        self.ui.m_sprLineUp:setVisible(true)
        self.ui.m_ruleContent1:setVisible(true)
        self.ui.m_ruleContent2:setVisible(false)
        self.ui.m_desTxt:setString("")
        
        if self.m_curStatus ~= PveStage.MATCHING_STAGE then
            -- self.ui.m_desTxt:setString(self.m_tabDesTbl[1])
            self:addRuleContent(self.ui.m_ruleContent1, self.m_tabDesTbl[1])
        else
            -- self.ui.m_desTxt:setString('')
            self.ui.m_ruleContent1:setVisible(false)
        end
    end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function PveEntranceView:toggleIdx( switchIdx )
	self.m_curIdx = switchIdx
    local curStatus = self.m_curStatus
    self.ui.m_desTxt:setVisible(switchIdx == 1 and curStatus ~= PveStage.MATCHING_STAGE)
    self.ui.m_listView:setVisible(switchIdx == 1 and curStatus == PveStage.MATCHING_STAGE)
    -- self.ui.m_desTxt:setString(self.m_tabDesTbl[2])
    self.ui.m_sprLineUp:setVisible(false)
    self.ui.m_ruleContent1:setVisible(false)
    self.ui.m_ruleContent2:setVisible(switchIdx ~= 1)
    self:addRuleContent(self.ui.m_ruleContent2, self.m_tabDesTbl[2])
    self.ui.m_desTxt:setString(self.m_tabDesTbl[1])
    -- if curStatus ~= PveStage.MATCHING_STAGE then
    --     self.ui.m_desTxt:setString(self.m_tabDesTbl[switchIdx])
    -- else
    --     self.ui.m_desTxt:setString('')
    -- end
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveEntranceView:onEnter()
    -- 52630580=艾达世界
    self.ui.m_titleTxt:setString(getLang('52630580'))
    UIComponent:call("showPopupView", 1)
    self:refreshTask()
    -- self:call("showCloseBtn", true)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveEntranceView:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEntranceView:onCleanup()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "hero_info_refresh")
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end
---------------------------------------------------------------------------------------------
-- onClickBtnFaq -- 点击说明
---------------------------------------------------------------------------------------------
function PveEntranceView:onClickBtnFaq()
    LuaController:call("showFAQ","45331")
end
---------------------------------------------------------------------------------------------
-- onClickRank -- 前往报名排行榜
---------------------------------------------------------------------------------------------
function PveEntranceView:onClickRank()
    -- self.m_pveEntranceMgr:showRankView()
    if PVEDataCtl:getPveGameItemIdFun() then
        local view = Drequire("game.PVE2023.PveBag.PVEBuyItemView"):create()
        PopupViewController:addPopupInView(view)
    end
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveEntranceView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveEntrance.View.PveEntranceCell", 1, 5, "PveEntranceCell")
    self.ui.m_listView:setTouchEnabled(false)
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveEntranceView:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- onClickPveTask -- 前往局外任务展示
---------------------------------------------------------------------------------------------
function PveEntranceView:onClickPveTask()
    self.m_pveEntranceMgr:showRewardView()
end
---------------------------------------------------------------------------------------------
-- updateTimer -- 更新倒计时
---------------------------------------------------------------------------------------------
function PveEntranceView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    local endTime = tonumber(self.m_data.endTime or 0) / 1000
    if endTime < getTimeStamp() then
        self.ui.m_openSigupTxt:setString('')
        return
    end
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last > 0 then
            self.ui.m_timeActTxt1:setString(format_time(last))
            local curStatus = self.m_curStatus
            if curStatus == PveStage.WAITING_STAGE then
                local signUpTime = atoi(self.m_data.signUpTime) / 1000
                local curTime = getTimeStamp()
                if signUpTime > curTime then
                    -- 52630589=报名开启：{0}
                    self.ui.m_openSigupTxt:setString(getLang('52630589',format_time(signUpTime - curTime)))
                else
                    self.ui.m_btnSignUp:setEnabled(false)
                end
            elseif curStatus == PveStage.MATCHING_STAGE then 
                local joinPveTime = atoi(self.m_data.joinPveTime)
                if joinPveTime == -1 then
                    -- self.ui.m_btnSignUp:setEnabled(false)
                    self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_zhihui_da.png"), CCControlStateNormal);
                    self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_zhihui_da.png"), CCControlStateHighlighted);
                    self.ui.m_openSigupTxt:setString(getLang('52630578'))
                else
                    local curTime = getTimeStamp()
                    if joinPveTime/1000 > curTime then
                        -- 52630577={0}后开放
                        -- self.ui.m_btnSignUp:setEnabled(false)
                        self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_zhihui_da.png"), CCControlStateNormal);
                        self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_zhihui_da.png"), CCControlStateHighlighted);
                        self.ui.m_openSigupTxt:setString(getLang('52630577',format_time(joinPveTime/1000 - curTime)))
                    else
                        self.ui.m_btnSignUp:setEnabled(true)
                        self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_da.png"), CCControlStateNormal);
                        self.ui.m_btnSignUp:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_da.png"), CCControlStateHighlighted);
                    end
                end
            end
        else
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
        end
    end)
end
---------------------------------------------------------------------------------------------
-- onClickSignUp -- 点击报名、报名榜、进入pve
---------------------------------------------------------------------------------------------
function PveEntranceView:onClickSignUp( pSender )
    local curStatus = self.m_curStatus
    if curStatus == PveStage.WAITING_STAGE then
        if utils.delayClickBtn(pSender, 1) then
            return
        end
        if self.m_data.isSignUp == '1' then
            self:onClickRank()
        else
            self.m_commond:reqSignup()
        end
    elseif curStatus == PveStage.MATCHING_STAGE then
        if utils.delayClickBtn(pSender, 5) then
            return
        end
        local joinPveTime = atoi(self.m_data.joinPveTime)
        if joinPveTime == -1 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630578"))
            return
        else
            local curTime = getTimeStamp()
            if joinPveTime/1000 > curTime then
                -- 52630577={0}后开放
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630577", format_time(joinPveTime/1000 - curTime)))
                return 
            end
        end

        -- GameController:call("showWaitInterface")
        self.m_commond:reqEnterPve()
    end
end
---------------------------------------------------------------------------------------------
-- refreshData -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEntranceView:refreshData()
    PveEntranceMgr.getInstance():getEntranceCommod():reqData()
end

function PveEntranceView:addRuleContent(parent, ruleStr)
	parent:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = parent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    parent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(ruleStr, "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(108, 49, 18))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end
return PveEntranceView
