
NationalWarStatuePopup = class("NationalWarStatuePopup", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

function NationalWarStatuePopup:create( index )
    local ret = NationalWarStatuePopup.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function NationalWarStatuePopup:initView( index )
    Dprint("@@ NationalWarStatuePopup:initView".. tostring(index))
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    Dprint("cityInfo", cityInfo)
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    self.m_luaMap = cityInfo:call("getLuaMap")
    dump(self.m_luaMap, "NationalWarStatuePopup")
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    Dprint("NationalWarStatuePopup:initView finish")
    return true
end

function NationalWarStatuePopup:initNodeEvent()
    local function onNodeEvent(event)
        Dprint("@@ onNodeEvent",event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function NationalWarStatuePopup:onEnter()
   
end

function NationalWarStatuePopup:onExit()
    
end

function NationalWarStatuePopup:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:setStatueButtons(setCallBack)
end

function NationalWarStatuePopup:setStatueButtons( setCallBack )
    Dprint("setStatueButtons")
    self:call("setButtonCount", 1)
    setCallBack(getLang("9200813"), 1, self.onInfoClick, TileButtonState.ButtonCrown)
end

function NationalWarStatuePopup:onInfoClick( ... )
    local detailsView = Drequire("game.NationalWar.NationalWarHonorView"):create()
    PopupViewController:addPopupInView(detailsView)
end

function NationalWarStatuePopup:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
