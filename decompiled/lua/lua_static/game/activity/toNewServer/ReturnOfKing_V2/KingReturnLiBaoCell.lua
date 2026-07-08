local KingReturnLiBaoCell = class("KingReturnLiBaoCell ",
	function ( )
		return cc.TableViewCell:create()
	end
)

KingReturnLiBaoCell.__index = KingReturnLiBaoCell
local spr_widwid = 68
if CCCommonUtilsForLua:call("isIosAndroidPad") then
    spr_widwid = spr_widwid * 2.4
end
function KingReturnLiBaoCell:create()
    local cell = KingReturnLiBaoCell.new()
    Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoCell_ui"):create(cell, 0)
    return cell
end

function KingReturnLiBaoCell:refreshCell(info, idx)
    -- dump(idx,"hxq idx is")
    -- dump(info,"hxq info is")
    self.index = idx
    self.itemId = info.id
    self.count = info.count
    self.type = info.type
    self.showType = info.showType
    self.infoReward = info.infoReward

    self:setView()
end

function KingReturnLiBaoCell:setView(  )
    self.ui.m_picNode:removeAllChildren()
    -- dump(self.showType,"hxq self.showType is")
    if self.showType == "reward" and self.infoReward then
        local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
        LibaoCommonFunc.createRewardItemTouchNode({
                reward = self.infoReward,
                iconNode = self.ui.m_picNode,
                iconSize = 47,
                numLabel = self.ui.m_num,
                nameLabel = self.ui.m_name,
                })
    elseif self.showType == "xml" or self.showType == "serverold" then
        if self.type == "7" then
            local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.itemId))
            if not tinfo then return end
            CCCommonUtilsForLua:createGoodsIcon(tinfo:getProperty("itemId"), self.ui.m_picNode, cc.size(47, 47))
            local goodsName = CCCommonUtilsForLua:call("getNameById", tostring(tinfo:getProperty("itemId")))
            self.ui.m_name:setString(goodsName)
        elseif self.type == "14" then
            local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(self.itemId)) --EquipmentInfo
            if not eInfo then
                return
            end

            local ei_name = eInfo:call("getName")
            local ei_color = eInfo:call("getColor")
            thisColor = tonumber(ei_color)
            nameStr = getLang(ei_name)
            self.ui.m_name:setString(nameStr)
            local ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", ei_color)

            local ebgIcon = CCLoadSprite:call("createSprite", ebgPath) -- Sprite
            CCCommonUtilsForLua:call("setSpriteMaxSize", ebgIcon, 47, true)
            self.ui.m_picNode:addChild(ebgIcon)

            local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(self.itemId))
            local eicon = CCLoadSprite:call("createSprite", epicStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
            CCCommonUtilsForLua:call("setSpriteMaxSize", eicon, 43, true)
            self.ui.m_picNode:addChild(eicon)
        end
	elseif self.showType == "servernew" then
        local iconName
        local speName
        if self.itemId == "extraExp" then
            speName = getLang("107509")--返回领主经验
            iconName = "item505.png"
        elseif self.itemId == "extraGold" then
            iconName = "item406.png"
            speName = getLang("107518")--返回金币
        elseif self.itemId == "extraVIPScore" then
            iconName = "item405.png"
            speName = getLang("103009")--返回领主VIP点数        
        end
        self.ui.m_name:setString(speName)
        local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", 4)
        local bgSpr = CCLoadSprite:createSprite(bgPicName)
        if bgSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(bgSpr, 55, true)
            self.ui.m_picNode:addChild(bgSpr)
        end
        local spr = CCLoadSprite:createSprite(iconName) 
        if spr then
            CCCommonUtilsForLua:setSpriteMaxSize(spr, 55, true)
            self.ui.m_picNode:addChild(spr)
        end
	end
        
    if self.showType ~= "reward" then
        self.count = CC_CMDITOA(self.count)
        self.ui.m_num:setString("X"..self.count)
    end
    local l_wid = self.ui.m_num:getContentSize().width + 15
    
    if l_wid > spr_widwid then
        self.ui.m_NumTextBg:setScaleX(l_wid/spr_widwid)
    end
end

return KingReturnLiBaoCell