
local allianceSignHelpView = class("allianceSignHelpView",
    function()
        return PopupBaseView:create()
    end
)
allianceSignHelpView.__index = allianceSignHelpView

function allianceSignHelpView:create()
    dump("allianceSignHelpView:create+++")
    local view = allianceSignHelpView.new()
    Drequire("game.allianceSignHelp.allianceSignHelpView_ui"):create(view, 4)
    if view:initView() then
        return view
    end
    return ret
end

function allianceSignHelpView:initView()
    dump("allianceSignHelpView:initView+++")
    self.ui.m_titleLabel:setString(getLang("4510007"))
    self.ui.m_desLabel:setString(getLang("4510009"))
    
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function allianceSignHelpView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function allianceSignHelpView:onAllianceHelpDataBack( obj )
    dump(obj, "allianceSignHelpView:onAllianceHelpDataBack+++")
    if obj then
        local rwdId = obj:getCString()
        dump({rwdId}, "allianceSignHelpView:onAllianceHelpDataBack+++")
    end
    self:fillRwdData(false)
    self:checkAndShowData()
end

function allianceSignHelpView:onEnter()
    dump("allianceSignHelpView:onEnter+++")
    registerScriptObserver(self, self.onAllianceHelpDataBack, MSG_GET_REWARD_DETAIL_BACK)
    self:initData()
end

function allianceSignHelpView:onExit()
    dump("allianceSignHelpView:onExit+++")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

 -- "30050060" = {
 --     "id"     = "30050060"
 --     "reward" = "251467"
 --     "score"  = "1;6"
 --     "title"  = "4510048"
 -- }
 -- "30050061" = {
 --     "id"     = "30050061"
 --     "reward" = "251466"
 --     "score"  = "7;14"
 --     "title"  = "4510049"
 -- }
function allianceSignHelpView:initData()
    dump("allianceSignHelpView:initData+++")
    self.ctrlTbl = {}
    local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("k_alliance_signin_reward")
    -- dump(xmlDataRule, "k_alliance_signin_reward is+++: ")
    if not xmlDataRule then 
        return
    end
    for k,v in pairs(xmlDataRule) do
        table.insert(self.ctrlTbl, v)
    end
    local function sortfunction1( a,b )
        return tonumber(b.id) > tonumber(a.id)
    end 
    table.sort( self.ctrlTbl,  sortfunction1)
    self:fillRwdData(true)
    self:checkAndShowData()
end

function allianceSignHelpView:fillRwdData(bNeedReqData)
    for k,item in pairs(self.ctrlTbl) do
        local rwd = GlobalData:call("getCachedRewardData", item.reward)
        if rwd then
            local rwdData = arrayToLuaTable(rwd)
            -- dump(rwdData, "already has rwdData+++")
            item.rwdList = rwdData
        else
            if bNeedReqData then
                dump(item.reward, "req rwdData+++")
                GlobalData:call("checkAndRequestRewardData", item.reward)
            end
        end
    end
end

function allianceSignHelpView:checkAndShowData()
    if not self.ctrlTbl or self.isTableViewDataSet then 
        return 
    end
    local isAllDataOk = true
    for k,v in pairs(self.ctrlTbl) do
        if v and not v.rwdList then
            dump("not all help data ok+++")
            isAllDataOk = false
            break
        end
    end
    if isAllDataOk then
        if not self.isTableViewDataSet then
            self.isTableViewDataSet = true
            -- dump(self.ctrlTbl,"fillRwdData self.ctrlTbl+++",10)
            self.ui:setTableViewDataSource("m_itemTableView", self.ctrlTbl)
        end
    end
end

function allianceSignHelpView:onTouchBegan(x, y)
    -- dump("allianceSignHelpView:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function allianceSignHelpView:onTouchMoved(x, y)
    self.touchedInView = false
end

function allianceSignHelpView:onTouchEnded(x, y)
    -- dump("allianceSignHelpView:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return allianceSignHelpView