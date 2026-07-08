-- 新海域雕像弹出圈
SeaWarStatuePopView = class("SeaWarStatuePopView", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

function SeaWarStatuePopView:create( index )
    local ret = SeaWarStatuePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function SeaWarStatuePopView:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    self.m_luaMap = cityInfo:call("getLuaMap")
    -- dump(self.m_luaMap, "SeaWarStatuePopView")
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

function SeaWarStatuePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function SeaWarStatuePopView:onEnter()
   
end

function SeaWarStatuePopView:onExit()
    
end

function SeaWarStatuePopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:setStatueButtons(setCallBack)
end

function SeaWarStatuePopView:setStatueButtons( setCallBack )
    Dprint("setStatueButtons")
    self:call("setButtonCount", 1)
    setCallBack(getLang("9200813"), 1, self.onInfoClick, TileButtonState.ButtonCrown)
end

function SeaWarStatuePopView:onInfoClick( ... )
    local detailsView = Drequire("game.seaWar.king.SeaWarKingInfoView"):create()
    PopupViewController:addPopupInView(detailsView)
end

function SeaWarStatuePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
