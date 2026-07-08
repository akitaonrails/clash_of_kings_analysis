
local superClass = Drequire("game.RechargeLegend.RechargeLegendView")
local RechargeLegendViewV1 = class("RechargeLegendViewV1",superClass)

function RechargeLegendViewV1:create(actId)
 local view = RechargeLegendViewV1.new()

    local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
    local path = "game.RechargeLegend.RechargeLegendViewV1_ui"
    local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_rootNode")
 --   Drequire("game.RechargeLegend.RechargeLegendViewV1_ui"):create(view, 4)
    
    view.updateView = self.updateView
    view.onClickRankBtn = self.onClickRankBtn
    view.onEnter = self.onEnter
    view.onPayDataBack = self.onPayDataBack
    if view:initView(actId) then


        -- view:makeProgress()
        -- view:createSwitchBtns()
        return view
    end
    return false
end

function RechargeLegendViewV1:onCleanup()
	
    GlobalDataCtr.setGoldButtonByBullionPaymement(true,"m_goldNewNode")
end 

function RechargeLegendViewV1:updateView()
    self.ui.m_pLabelTotalGold:setString(RechargeLegendController:getTotalGoldLabelStr())
    self.ui.m_pLabelTotalPeople:setString(RechargeLegendController:getTotalPeopleLabelStr())
    self.ui.m_pNodeGoldTable:removeAllChildren()
    self.ui.m_pNodeManTable:removeAllChildren()

    GlobalDataCtr.setGoldButtonByBullionPaymement(false,"m_goldNewNode")

    if CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge_newui") then -- 联盟累充 新界面
        -- 检查奖励信息是否存在
        -- self.m_alliance_recharge = RechargeLegendController:getRewardIds()
        if not RechargeLegendController:checkIsGetReward() then
            return
        end
        self.ui.node_new:setVisible(true)
        self.ui.node_bottom:setVisible(false)
        self.ui.node_old:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.btn_Charge, getLang("111910"))

        local allData = RechargeLegendController:getAllData()
        local totalPeople = tonumber(allData.totalPeople)
        local totalRecharge = tonumber(allData.totalRecharge)
        local function _touchFunc(beShow, itemData, x, y)
            if beShow then
                self.descNode:setVisible(true)

                local itemId = itemData.value.id
                local name = CCCommonUtilsForLua:getPropById(itemId, "name")
                local content = CCCommonUtilsForLua:getPropById(itemId, "description")
                self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
                local contentSize = self.descNode:getContentSize()
                self.descNode:setPositionY(y + contentSize.height*0.5)
                if CCCommonUtilsForLua:isIosAndroidPad() then
                    self.descNode:setPositionY(y / 2.4 + contentSize.height*0.5)
                end
            else
                self.descNode:setVisible(false)
            end
        end

        self.m_tableDatabottom = {}
        local goldData = RechargeLegendController:getGoldTableViewData()
        local manData = RechargeLegendController:getManTableViewData()

        if goldData and manData then
            -- utils.dump(goldData,"goldData is,,,")
            -- utils.dump(manData,"manData is,,,")
            function sortByIdAndIsGet(a,b)
                -- return tonumber(a.level) < tonumber(b.level)
                if tonumber(a.state) == tonumber(b.state) then
                    if tonumber(a.bottom) < tonumber(b.bottom) then
                        return true
                    else
                        return false
                    end
                elseif tonumber(a.state) < tonumber(b.state) then
                    return false
                elseif tonumber(a.state) > tonumber(b.state) then
                    return true
                end
            end

            for i,v in ipairs(goldData) do
                if v.state and v.state == "0" then
                    v.state = "1.5"
                end
            end
            -- table.sort( goldData, sortByIdAndIsGet )

            for i,v in ipairs(manData) do
                if v.state and v.state == "0" then
                    v.state = "1.5"
                end
            end

            -- table.sort( manData, sortByIdAndIsGet )

            local rewardData = RechargeLegendController:getRewardData()
            -- utils.dump(rewardData,"rewardData is,,,")
            -- 标题1
            local tempTbl = {}
            -- tempTbl.type = 1
            -- tempTbl.costPoint = totalRecharge
            -- table.insert(self.m_tableDatabottom , tempTbl)

            local not_ids = {}
            for i,v in ipairs(goldData) do
                local tempTbl = {}
                tempTbl.type = 2
                tempTbl.rewardMax = tonumber(v.target)
                tempTbl.costPoint = totalRecharge
                tempTbl.state = v.state
                tempTbl.costReward = rewardData[v.reward]
                tempTbl._info = v
                if not tempTbl.costReward then
                    -- cclog("be here 1,,,")
                    table.insert(not_ids,v.reward)
                end
                table.insert(self.m_tableDatabottom , tempTbl)

                tempTbl.touchFunc = _touchFunc
                tempTbl.parent = self.ui.m_rewardListNode
            end
            -- 标题2
            local tempTbl = {}
            -- tempTbl.type = 3
            -- tempTbl.costPoint = totalPeople
            -- table.insert(self.m_tableDatabottom , tempTbl)

            for i,v in ipairs(manData) do
                local tempTbl = {}
                tempTbl.type = 4
                tempTbl.rewardMax = tonumber(v.target)
                tempTbl.costPoint = totalPeople
                tempTbl.state = v.state
                tempTbl.costReward = rewardData[v.reward]
                tempTbl._info = v
                if not tempTbl.costReward then
                    table.insert(not_ids,v.reward)
                end
                table.insert(self.m_tableDatabottom , tempTbl)

                tempTbl.touchFunc = _touchFunc
                tempTbl.parent = self.ui.m_rewardListNode
            end

            -- utils.dump(not_ids,"no reward,,,,")
        end
        -- 下方列表
        local function handle_flag(flag_str,tIdx)
            local t = {
                type = 5,
                _info = string.split(allData.goldAllianceIcon,";"),
                costPoint = totalRecharge,
                touchFunc = _touchFunc,
                parent = self.ui.m_rewardListNode
            }
            if not string.isNilOrEmpty(flag_str) then
                table.insert(self.m_tableDatabottom,tIdx,t)
            end
        end

        handle_flag(allData.goldAllianceIcon,1)
        handle_flag(allData.peopleNumAllianceIcon,2)

        self.ui:setTableViewDataSource("m_rewardListNode", self.m_tableDatabottom)
    else
        self.ui.node_bottom:setVisible(true)
        self.ui.node_old:setVisible(true)
        self.ui.node_new:setVisible(false)
        local data = RechargeLegendController:getGoldTableViewData()
        dump(data,"data1+++")
        local view = Drequire("game.RechargeLegend.RechareLegendProView").create(data, Recharge_Legend_Total_Recharge)
        if view then
            self.ui.m_pNodeGoldTable:addChild(view)
        end
        
        data = RechargeLegendController:getManTableViewData()
        dump(data,"data2+++")
        view = Drequire("game.RechargeLegend.RechareLegendProView").create(data, Recharge_Legend_Total_People)
        if view then
            self.ui.m_pNodeManTable:addChild(view)
        end
    end

    self:offsetTableView(-200)
    self:makeProgress()
end

function RechargeLegendViewV1:offsetTableView(deltaY)
    if not self.m_hadOffsetY then
        self.m_hadOffsetY = true
        deltaY = deltaY or 0
        local ts = self.ui.m_rewardListNode:getViewSize()
        self.ui.m_rewardListNode:setViewSize(cc.size(ts.width,ts.height + deltaY))
        self.ui.m_rewardListNode:reloadData()
    end
end


function RechargeLegendViewV1:makeProgress(  )
    local all_d = RechargeLegendController:getAllData()
    if table.isNilOrEmpty(all_d) then
        return
    end

    if self.m_progress then
        return
    end

    local r1 = string.splitNSep(all_d.rewardLimit2Gold,"|;")
    local r2 = string.splitNSep(all_d.rewardLimit2Dialog,"|;")

    local curPro = tonumber(RechargeLegendController:getUserPayGold())
    local maxPro = tonumber(r2[#r2][2])

    local createFucs = {}

    local maishou_arr = {}
    for i,v in ipairs(r2) do
        local t = {r1[i+1][2],v[2]}
        local maishou = Drequire("game.RechargeLegend.RechargeLegendMaiShou"):create(t)
        table.insert(maishou_arr,maishou)
        table.insert(createFucs,function (  )
            return {maishou,tonumber(r1[i+1][2])}
        end)
    end

    local refreshFuncs = {}
    for i,v in ipairs(r2) do
        table.insert(refreshFuncs,function ( initFlag )
            local needScale = not initFlag
            maishou_arr[i]:setHighLight(needScale)
        end)
    end

    local pClass = Drequire("utils.customProgressBar")
    -- local tp = utils.getExtendClass("customProgressBar").create(nil,{2,1000},{40},createFucs)
    local tp = pClass.create(nil,{curPro,maxPro},{110,"PRO_lvse.png"},createFucs,refreshFuncs)
    self.m_progress = tp
    self.ui.m_pro1:addChild(tp)
    tp:focusPercent()


    self.ui.m_coinDesc:setString(getLang("9200740"))
    -- self:runAction(utils.getDelayAction(2,function (  )
    --     -- tp:setProgressWithTime(2500,6)
    --     tp:setProgress(2500,6)
    -- end))
end

function RechargeLegendViewV1:toggleIdx( idx )
    
end

-- function RechargeLegendViewV1:addRankView()
--     local configLocal = {
--         name = "festival_mall",
--         id = "35366001",
--         title = "182045"
--     }
--     local configGlobal = {
--         name = "festival_mall",
--         id = "35366002",
--         title = "182044"
--     }
--     local viewSize = self.ui.m_rankNode:getContentSize()
--     local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithTwoGroup(
--         configLocal, configGlobal, viewSize
--     )
--     if rankView then
--         if self.rankView then
--             self.ui.m_rankNode:removeChild(self.rankView,true)
--         end
--         self.rankView = rankView
--         self.ui.m_rankNode:addChild(self.rankView)
--     end
-- end

function RechargeLegendViewV1:createSwitchBtns(  )
    local tr = Drequire("utils.switchBtnGroup").create(3,handler(self,self.toggleIdx))
    self.ui.m_switchRoot:addChild(tr)

    local langs = {"9200237","140476","140477"}
    local btns = tr:getBtns()
    for i,v in ipairs(btns) do
        CCCommonUtilsForLua:setButtonTitle(v, getLang(langs[i]))
    end
end

function RechargeLegendViewV1:onClickRankBtn()
    local view = Drequire("game.RechargeLegend.RechargeLegendRankView").create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function RechargeLegendViewV1:onEnter()
    superClass.onEnter(self)
    self:_refreshPro()
end

function RechargeLegendViewV1:_refreshPro( needAct )
    if self.m_progress then
        local curPro = tonumber(RechargeLegendController:getUserPayGold())
        self.m_progress:setProgress(curPro,needAct and 1 or nil)
    end
end

function RechargeLegendViewV1:onPayDataBack()
    superClass.onPayDataBack(self)
    self:makeProgress()
    self:runAction(utils.getDelayAction(1,function (  )
        self:_refreshPro(true)    
    end))
end

function RechargeLegendViewV1:onHelpBtnClick()
    CCCommonUtilsForLua:call("flyText", getLang("9461095"))
end

return RechargeLegendViewV1



