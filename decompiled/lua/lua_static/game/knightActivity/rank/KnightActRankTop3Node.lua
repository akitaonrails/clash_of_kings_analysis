--前三名展示
local KnightActRankTop3Node = class( "KnightActRankTop3Node",
    function()
        return cc.Node:create()
    end
)

local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

--头部排行
local rankNumPicNames = {
    "Alliance_Ranking2.png",
    "Alliance_Ranking3.png",
    "Alliance_Ranking4.png"
}
--骑士王国头部排行
local rankNumKingNames = {
    "Icon_knight_rank_1.png",
    "Icon_knight_rank_2.png",
    "Icon_knight_rank_3.png"
}

--包箱
local rankBoxPicNames = {
    "common11baoxiangjin.png",
    "common11baoxianglan.png",
    "common11baoxianghui.png"
}
--背景
local nodeBGNames = {
    "BG_Ranking_01.png",
    "BG_Ranking_02.png",
    "BG_Ranking_03.png"
}
function KnightActRankTop3Node:create(rank, info, parent)
    local node = KnightActRankTop3Node.new()
    utils.getExtendClass("Template_ui"):create(node,"KnightActRankTop3Node.ccbi",0,nil,true,{"onClickPicBtn"})    
    node:initNode(rank, info, parent)
    return node
end

function KnightActRankTop3Node:initNode(rank, info, parent)
    -- dump(info,"hxq info is ")
    self.rank = rank
    self.info = info
    self.parent = parent
    --王国排行调整
    local isKingdom = self.parent.m_type == 3
    local rankIndex = info and tonumber(info.rank) or rank
    rankIndex = math.min(rankIndex,3)
    local rankNumSprName = isKingdom and rankNumKingNames[rankIndex] or rankNumPicNames[rankIndex]
    local sf = CCLoadSprite:call("getSF", rankNumSprName)
    if sf then
        self.ui.m_rankNumSpr:setSpriteFrame(sf)
    end
    if isKingdom then
        self.ui.m_rankNumSpr:setScale(1)
        self.ui.m_rankNumSpr:setPositionY(215)
    end

    local nodeBGName = nodeBGNames[rankIndex]
    sf = CCLoadSprite:call("getSF", nodeBGName)
    if sf then
        self.ui.m_nodeBG:setSpriteFrame(sf)
    end

    self.ui["m_nameLabel"]:setString("")
    self.ui["m_powerLabel"]:setString("")
    self.ui["m_serverLabel"]:setString("")
    if self.info and self.info.knight_type == 3 then
        self:setNodeInfo2()
    else
        self:setNodeInfo()
    end
end

function KnightActRankTop3Node:setNodeInfo()
    if not self.info then
        self.ui.m_nameLabel:setString("")
        self.ui.m_powerLabel:setString("")
        self.ui.m_serverLabel:setString("")
    else
        local str = self.info.name or ""
        if self.info.sid and self.info.sid ~= "" then
            local serverId = resetGreenServerId(self.info.sid)
            str = str.."#"..serverId
        end
        self.ui["m_nameLabel"]:setString(str)
        local _score = tonumber(self.info.totalScore) or 0
        self.ui["m_powerLabel"]:setString(CC_CMDITOAL(_score))

        self.ui["m_headNode"]:removeAllChildren()

        local pic = self.info and self.info.pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local head = CCLoadSprite:call("createSprite", pic)
        head:setScale(0.5)
        self.ui["m_headNode"]:addChild(head)
        local picVer = tonumber(self.info and self.info.picVer or 0)
        local uid = self.info.uid
        local picfraId = self.info and self.info.picfraId
        picfraId = picfraId or ""
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
        self.ui.m_headNode:addChild(headIcon)
        if self.info.knightTitle then
            self.ui.m_serverLabel:setString(self.info.knightTitle)
        end
        if self.info.knightIcon then
            local icon_spr = CCLoadSprite:createSprite(self.info.knightIcon)
            self.ui.m_titleIconNode:removeAllChildren()
            self.ui.m_titleIconNode:addChild(icon_spr)
            CCCommonUtilsForLua:setSpriteMaxSize(icon_spr, 65, true)
        end
    end
end

function KnightActRankTop3Node:setNodeInfo2()
    if not self.info then
        self.ui.m_nameLabel:setString("")
        self.ui.m_powerLabel:setString("")
        self.ui.m_serverLabel:setString("")
    else               
        --积分
        local score = tonumber(self.info.knightScore) or 0
        text = getLang("682239",CC_CMDITOAL(score))
        self.ui.m_serverLabel:setString(text)
        local name_str = self.info.name or ""
        if CCCommonUtilsForLua:isFunOpenByKey(KnightActConstData.rankShowPeople) then
            --骑士总数
            local totalNum = tonumber(self.info.knightNum) or 0
            local text = getLang("682238",CC_CMDITOAL(totalNum))
            self.ui.m_powerLabel:setString(text)
            --本期通过人数
            local passNum = tonumber(self.info.knightUpgradeNum) or 0
            text = getLang("682240",CC_CMDITOAL(passNum))
            self.ui.m_passNumLbl:setString(text)
            self.ui.m_nameLabel:setString(name_str)
        else
            if self.info.sid and self.info.sid ~= "" then
                local serverId = resetGreenServerId(self.info.sid)
                self.ui.m_nameLabel:setString(getLang("105047")..serverId)            
            end
            self.ui.m_powerLabel:setString(name_str)
        end
        
        --国王名称
        -- local str = self.info.kingName or ""
        -- self.ui.m_kingNameLbl:setString(str)

        self.ui.m_headNode:removeAllChildren()
        local bPath = CCCommonUtilsForLua:call("getCountryIconByName", self.info.banner or "")
        if not string.isNilOrEmpty(bPath) then
            local banner = CCLoadSprite:call("createSprite", bPath)
            CCCommonUtilsForLua:call("setSpriteMaxSize", banner, 75, true)
            self.ui.m_headNode:addChild(banner)
        end
    end
end

function KnightActRankTop3Node:onClickPicBtn()
    if not string.isNilOrEmpty(self.info.uid) then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self.info.uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

return KnightActRankTop3Node
