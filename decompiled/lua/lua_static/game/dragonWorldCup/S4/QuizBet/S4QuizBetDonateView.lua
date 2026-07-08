-- 世界杯S4 竞猜 物资捐献界面
local S4QuizBetDonateView = class("S4QuizBetDonateView", PopupBaseView)

function S4QuizBetDonateView:create(data)
    local view = S4QuizBetDonateView.new()
    Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetDonateView_ui"):create(view, 0)
    view:initView(data)
    return view
end

function S4QuizBetDonateView:initView(data)
    self.select_data = {}
    self.m_data = {}
    for k, v in ipairs (data) do 
        local fn = function (id, num)
            self.select_data [id] = num
        end
        v.fn = fn
        table.insert( self.m_data, #self.m_data+1 , v )
    end
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
end

function S4QuizBetDonateView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function S4QuizBetDonateView:onExit()

end

function S4QuizBetDonateView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function S4QuizBetDonateView:onClickDonate()
    local chooseGoods = false
    local strGoods = ""
    local paramsTbl = {}
    for k, v in pairs(self.select_data) do
        if atoi(v) > 0 then
            chooseGoods = true
            local name = CCCommonUtilsForLua:getPropById(tostring(k), "name")
            strGoods = strGoods .. string.format( "%sx%s ", getLang(name), CC_ITOA_K(atoi(v)))

            table.insert( paramsTbl, #paramsTbl+1, {id=tostring(k), num=tostring(v)} )
        end
    end

    if chooseGoods then
        local fn = function ()
            local paramsArr = luaToArray(paramsTbl)  
            utils.requestServer('worldcup.donate', 
                {{"goods",paramsArr}}, nil, function ( tbl )
                        -- dump(tbl, "worldcup.donate", 10)
                        postNotification("MsgS4QuizBetChampionView")
                        if tbl.goods then
                            self:initView(tbl.goods)
                        else
                            self:closeSelf()
                        end
                end )
        end
        YesNoDialog:call("marchAlertShow", _lang("10200698") .. "\n" .. strGoods, cc.CallFunc:create(fn), cc.CallFunc:create(function() end))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681007"))
    end
end

return S4QuizBetDonateView