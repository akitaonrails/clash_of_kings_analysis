
local PveTilePopUp = class("PveTilePopUp", 
	function() 
		return cc.Layer:create()
	end
)

PveTilePopUp.__index = PveTilePopUp

ccb["PveTilePopUpOwner"] = {}
local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")
function PveTilePopUp:create(base_id,level,pos)
	MyPrint("-------call PveTilePopUp:create -----")
	local view = PveTilePopUp.new()
	if view:initBase(base_id,level,pos) == true then
		return view
	end
	return nil
end

function PveTilePopUp:initBase(base_id,index,pos) 
    self.m_index =  index
    self.npc_id = base_id
    self.m_pos = pos
    MyPrint("PveTilePopUp index =",index,"id =",self.npc_id )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveTilePopUp.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveTilePopUp loadccb error")
        return false
    end
    
    self:addChild(nodeccb)
    local size = nodeccb:getContentSize()
    self:setContentSize(size)
    MyPrint("PveTilePopUp:initBase w",size.width)
    local btnFile3 = "tile_pop_icon4.png"
    local btnFile1 = "tile_pop_icon5.png"
    self.m_nameText2:setString(getLang("115018"));
    self.m_nameText3:setString(getLang("137531"));
    
    nodeccb:setAnchorPoint(cc.p(0.5, 0.5));
    self:setScale(0.9);

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
     self:registerScriptHandler(onNodeEvent)

    self.animationManager = ccb["PveTilePopUpOwner"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("FadeIn")
    return true
end

function PveTilePopUp:initTouch( ... )
	   function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
end

function PveTilePopUp:closePopup( ... )
    PveController:getInstance():removeTilePopUpMenu()
    -- self:removeFromParent()
end

function PveTilePopUp:onControlButton3( ... )--进攻
    if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_pve_lua") then
        local view = Drequire("game.CommonPopup.BattleView"):createViewForPve(0, self.m_pos, PveTrainingType.PveHeroTraining, self.m_index) -- PveHeroTraining = -1
        self:closePopup()
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    else
        local dict = CCDictionary:create()
        self.base_id = 1
        dict:setObject(CCString:create(self.m_pos), "XXindex")
        dict:setObject(CCString:create(self.m_index), "levelIndex")
        dict:setObject(CCString:create("OpenBattleMarchViewForPve"), "name")
        MyPrint("PveTilePopUp:onControlButton3 create index",self.m_index,"pos ",self.m_pos)
        self:closePopup()
        LuaController:call("openPopViewInLua", dict)
    end
end

function PveTilePopUp:onEnter( )
    -- body
end

function PveTilePopUp:onExit(  )
    -- self:removeFromParent()
end

function PveTilePopUp:onControlButton1( ... )--查看详情
    local m_enemyData = PveDataController:getInstance():getNpcDataBy( self.npc_id)
    m_enemyData.npc_id = self.npc_id
    MyPrint("clicked self.npc_id",self.npc_id)
   dump(m_enemyData , "m_enemyData")
    local npcview = Drequire("game.Training.PveNpcInfoView"):create(m_enemyData)
    PopupViewController:call("addPopupView", npcview)
     self:closePopup()
end


function PveTilePopUp:onTouchBegan(x, y)
    if touchInside(self.m_icon, x, y) then 
        return true
    end
    return false
end

function PveTilePopUp:onTouchMoved(x, y)
end

function PveTilePopUp:onTouchEnded(x, y)
  
end



return PveTilePopUp