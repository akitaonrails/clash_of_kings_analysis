
local PveHeroBuffCell = class("PveHeroBuffCell", 
    function() 
        return cc.TableViewCell:create()
    end
)
PveHeroBuffCell.__index = PveHeroBuffCell

function PveHeroBuffCell:create(data)
    MyPrint("-------call PveHeroBuffCell:create -----")
    local view = PveHeroBuffCell.new()
    if view:initBase(data) == true then
        return view
    end
    return nil
end

function PveHeroBuffCell:initBase( data)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveBuffInfoViewCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveHeroCardCell loadccb error")
        return false
    end
    dump(data,"PveHeroBuffCell:initBase")
    self:addChild(nodeccb)

    local tmp = string.split(data,";")
    local buff_id = tmp[1]
    local eff_num = tmp[2]
    if buff_id == nil or eff_num == nil then 
        return false
    end

    local icon_file = CCCommonUtilsForLua:getPropByIdGroup("test_hero_buff",buff_id, "buff_icon")..".png"
    local desc_id   = CCCommonUtilsForLua:getPropByIdGroup("test_hero_buff",buff_id, "desc")
    MyPrint("id  =",buff_id ,"icon_file =",icon_file,"desc_id = " ,desc_id)
    local icon =  CCLoadSprite:call("createSprite", icon_file)
    self.m_iconNode:addChild(icon)
    local str =string.format("%d",eff_num) 
    self.m_desLabel:setString(getLang(desc_id)..str.."%")
    return true
end
------------------------------------------------------------------------------------------------------------
local PveBuffInfoView = class("PveBuffInfoView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveBuffInfoView.__index = PveBuffInfoView


local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")
function PveBuffInfoView:create(levelIndex)
	MyPrint("-------call PveBuffInfoView:create -----")
	local view = PveBuffInfoView.new()
     Drequire("game.Training.PveBuffInfoView_ui"):create(view,1)
	if view:initBase(levelIndex) == true then
		return view
	end
	return nil
end

function PveBuffInfoView:initBase(levelIndex) 
    if self:init(true, 0) == false then
        return false    
    end
        
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    local cmd = Drequire("game.Training.PveGetLevelDetail"):create(levelIndex)
    cmd:send()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton,getLang("105260"))
    self.ui.m_titleLabel:setString(getLang("169034"))
    return true
end


function PveBuffInfoView:onEnter( ... )
    local function setBuffData(ref)
        self:setBuffData(ref)
    end
    local handler = self:registerHandler(setBuffData)
    CCSafeNotificationCenter:registerScriptObserver(self,handler,"MsgSetBuffData") 
end

function PveBuffInfoView:onExit( ... )
   CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgSetBuffData")  
end

function PveBuffInfoView:setBuffData( ref )
    local tmp = dictToLuaTable(ref)
    self.buff_list = {}
    dump(tmp,"PveBuffInfoView:setBuffData")
    local buffs  = tmp.params.buffNpcId
    local bufflist = string.split(buffs, ";")
    local size = 0
    for k,v in pairs(bufflist)  do
        local npcId = v
        MyPrint("npcId",v)
        local buff_str = CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",npcId, "enemybuff_show")
        local tmp = string.split(buff_str, "|")
        size = size +  1
        for kk,vv in pairs(tmp) do 
            local unit_tmp = vv
            table.insert(self.buff_list ,unit_tmp)
        end
    end
    if buffs == "" then 
        self.ui.m_desclbl:setString(getLang("4502077"))
        return 
    end

    dump(self.buff_list,"self.buff_list")
    self:refreshListViewDown()
end
function PveBuffInfoView:refreshListViewDown(  )
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 200, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 202, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 1, true)
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

     local list_size = self.ui.m_listNode:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.ui.m_listNode:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end

function PveBuffInfoView:getSize( table )
    local size = 0 
    for k,v in pairs(table) do 
        if table[size + 1] ~= nil then 
            size = size + 1
        end
    end
    return size 
end


function PveBuffInfoView:gridAtIndex(table, idx)
    if idx >= #self.buff_list then 
        return nil
    end
    local data = self.buff_list[idx + 1]
    local cell = PveHeroBuffCell:create(data)
    return cell
end

function PveBuffInfoView:numberOfCellsInTableView(table)
    return 4
end

function PveBuffInfoView:numberOfCellsInBoxTableView(table)
    return #self.buff_list / 2
end

function PveBuffInfoView:numberOfGridsInCell(multiTable)
    return 2
end

function PveBuffInfoView:gridBoxSizeForTable( ... )
    return 150, 150
end

function PveBuffInfoView:gridSizeForTable(table)
        return 280, 100
end



function PveBuffInfoView:onOkButtonClick()
    PopupViewController:call("removePopupView",self)
end

return PveBuffInfoView
