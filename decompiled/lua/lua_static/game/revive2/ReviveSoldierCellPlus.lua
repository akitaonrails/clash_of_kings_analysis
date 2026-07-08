ReviveSoldierLuaCellPlus  = ReviveSoldierLuaCellPlus or {}
ccb["ReviveSoldierLuaCellPlus"] = ReviveSoldierLuaCellPlus

ReviveSoldierCellPlus = class("ReviveSoldierCellPlus",
	function()
        return cc.Layer:create() 
	end
)
ReviveSoldierCellPlus.__index = ReviveSoldierCellPlus
function ReviveSoldierCellPlus:create(path,freeId,freeNum)
	local node = ReviveSoldierCellPlus.new()
	node:init(path,freeId,freeNum)
	return node
end
function ReviveSoldierCellPlus:init(path,freeId,freeNum)
    local dic1 = CCDictionary:create()
    self.rootPath = path
    self.freeId = freeId
    self.freeNum = freeNum
    local  proxy = cc.CCBProxy:create()
    local ccbiUrl = "ReviveSoldierLuaCellPlus_v2.ccbi"
	local  node  = CCBReaderLoad(ccbiUrl,proxy,ReviveSoldierLuaCellPlus)
    if(nil == node) then
        return
    end
    self:setContentSize(CCSize(566, 75))
    local  layer = tolua.cast(node,"cc.Layer")

    if false == self:onAssignCCBMemberVariable() then
        Dprint("ReviveSoldierCellPlus:initView____false")
        return false
    end

    local dic0 = CCDictionary:create()
    dic0:setObject(CCString:create(tostring(freeId)),"1")
    dic0:setObject(CCString:create(tostring("name")),"2")
    local namedia = CCCommonUtilsForLua:comFunc("getPropById",dic0):getCString()
    dic0 = CCDictionary:create()
    dic0:setObject(CCString:create(tostring(namedia)),"1")
    local sName = LuaController:comFunc("getLang",dic0):getCString()
    self.m_nameLabel:setString(tostring(sName))
    self.m_numLabel:setString(tostring(freeNum))
    MyPrint("player.click.revive sName:" .. sName .. ",freeNum:"..freeNum)

    local iconStr = "ico" .. tostring(freeId) .. "_small.png"
    local levelNum = (tonumber(freeId)%100)+1
    local levelStr = "Roman_" .. levelNum .. ".png"

    -- dic0 = CCDictionary:create()
    -- dic0:setObject(CCString:create(tostring(iconStr)), "1")
    -- local iconSpr = CCLoadSprite:comFunc("createSprite", dic0)
    -- iconSpr:setScale(0.8)
    local armyInfo = GlobalData:call("getArmyInfoById", tostring(freeId))
	if armyInfo then		
		local icon = SoldierIconCell:call("create", armyInfo:call("getHeadIcon"), 100,tostring(freeId),true,0,false)
        self.m_iconNode:addChild(icon)
    end

    dic0 = CCDictionary:create()
    dic0:setObject(CCString:create(tostring(levelStr)), "1")
    local levelSpr = CCLoadSprite:comFunc("createSprite", dic0)
    self.m_levelNode:addChild(levelSpr)
    MyPrint("player.click.revive iconStr:" .. iconStr .. ",----levelStr:"..levelStr)
  
    self:addChild(node)
end

function ReviveSoldierCellPlus:onAssignCCBMemberVariable()
    if nil ~= ReviveSoldierLuaCellPlus["m_nameLabel"] then
        self.m_nameLabel = tolua.cast(ReviveSoldierLuaCellPlus["m_nameLabel"],"cc.Label")
    end
    if nil == self.m_nameLabel then
        return false
    end

    if nil ~= ReviveSoldierLuaCellPlus["m_numLabel"] then
        self.m_numLabel = tolua.cast(ReviveSoldierLuaCellPlus["m_numLabel"],"cc.Label")
    end
    if nil == self.m_numLabel then
        return false
    end

    if nil ~= ReviveSoldierLuaCellPlus["m_iconNode"] then
        self.m_iconNode = tolua.cast(ReviveSoldierLuaCellPlus["m_iconNode"],"cc.Node")
    end
    if nil == self.m_iconNode then
        return false
    end

    if nil ~= ReviveSoldierLuaCellPlus["m_levelNode"] then
        self.m_levelNode = tolua.cast(ReviveSoldierLuaCellPlus["m_levelNode"],"cc.Node")
    end
    if nil == self.m_levelNode then
        return false
    end

    return true
end
