local TableViewSmoker = Drequire('Editor.TableViewSmoker')
local integrateWeekReturnView = class('integrateWeekReturnView', cc.Layer)

function integrateWeekReturnView:ctor(data,viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "WeekReturn_face")
    utils.getExtendClass( 'Template_ui' ):create(self,'WeekReturnView.ccbi',0,viewSize,true,{'onRateHelp'})
    self:initView()
end

function integrateWeekReturnView:onEnter()
end

function integrateWeekReturnView:onExit()
end

function integrateWeekReturnView:onCleanup()
    self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
end

function integrateWeekReturnView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateWeekReturn.integrateWeekReturnMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function integrateWeekReturnView:initView()
    self:initTableView()

    self.ui.m_actEndTime:setLocalZOrder(1)
    utils.attachBgToLabel(self.ui.m_actEndTime)
    self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)
    self:getMgrIns():unsetFirstFlag()
    return true
end

function integrateWeekReturnView:onInfoResp( tbl )
    if not tbl.taskArray then
        return
    end

    self.m_data = tbl

    local cd_comp = self.m_cd_comp
    if not cd_comp then
        cd_comp = utils.attachCDForLabel(self.ui.m_actEndTime,tonumber(tbl.endTime)/1000,{{func=function ( )
            PopupViewController:call("removeAllPopupView")
        end}},1,nil,"164056",{noCallWhenDuration0=false})
        self.m_cd_comp = cd_comp
    else
        cd_comp:reset(tonumber(tbl.endTime)/1000)
    end

    self:getConfitionFunc():unSetConditionSlot(1)
    local rewards = {}
    for _,v in ipairs(tbl.taskArray) do
        table.insertUnique(rewards,v.taskReward)
    end

	self:getRewardRequester():startReqIds(rewards)
    self:getConfitionFunc():startCall(function (  )
        local a = 100
        self:setTableViewDataSource("m_contentTable",tbl.taskArray)
    end)
end

function integrateWeekReturnView:getConfitionFunc(  )
    local condFunc = self.m_condFunc
    if not condFunc then
        condFunc = utils.getExtendClass("conditionFunc",true):create({false})
        self:addChild(condFunc)
        self.m_condFunc = condFunc
    end
    return condFunc
end

function integrateWeekReturnView:initTableView()
    TableViewSmoker:createView(self.ui,
        'm_contentTable', 
        "game.WelfareIntegrate.integrateWeekReturn.integrateWeekReturnViewCell", 
        cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        1, 'integrateWeekReturnViewCell')
end

function integrateWeekReturnView:setTableViewDataSource(tvName, data)
    TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function integrateWeekReturnView:onRateHelp( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end

    utils.showHelp( getLang('9461362'),getLang('9711730') )
end

function integrateWeekReturnView:getRewardRequester(  )
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function integrateWeekReturnView:onGetRewardDetailBack( data,fromType )
    local info_data = self.m_data
    local taskArray = info_data and info_data.taskArray
    if not table.isNilOrEmpty(taskArray) then
        for _,v in ipairs(data) do
            local find_info = table.findAll(taskArray,function ( cur )
                return cur.taskReward == v.id
            end)
            if not table.isNilOrEmpty(find_info) then
                for _,v1 in ipairs(find_info) do
                    v1.reward_data = v.data
                end
            end
        end
    end

    self.m_rewardBack = data
    self:getConfitionFunc():setConditionSlot(1)
end

return integrateWeekReturnView