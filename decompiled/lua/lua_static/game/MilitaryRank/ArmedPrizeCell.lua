--@author:MM
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCLoadSprite = CCLoadSprite
local tonumber = tonumber
local tostring = tostring
local atoi = atoi
local ArmedRankController = ArmedRankController

--class
local ArmedPrizeCell = class("ArmedPrizeCell",
    function()
        -- return cc.LayerColor:create()
        return cc.Node:create()
    end
)

--fields

--functions
function ArmedPrizeCell:create(dic, levelId, showBack, delegate) --view|dictT,string,bool,ArmedPrizeView*
    local ret = ArmedPrizeCell.new()
    if ret and ret:initView(dic, levelId, showBack, delegate) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedPrizeCell:initView(dic, levelId, showBack, delegate)
   
    local cellWidth = 562.5
    local cellHeight = 108
    local fontSize = 24
    if (dic==nil) then
        cellHeight = 52
        fontSize = 18
    end

    self:setContentSize(cc.size(cellWidth, cellHeight))
    local sp = nil
    if (showBack) then
        sp = CCLoadSprite:createSprite("wpjl_bj.png")
        sp:setAnchorPoint(cc.p(0, 0))
        self:addChild(sp)
        sp:setScaleX(22.50)
        sp:setScaleY(cellHeight/sp:getContentSize().height)
    end
    local labelTitle = cc.Label:createWithSystemFont("", "Helvetica", 22)
    labelTitle:setColor(cc.c3b(84, 50, 3))
    labelTitle:setAnchorPoint(cc.p(0, 0.5))
    self:addChild(labelTitle)
    labelTitle:setDimensions(170, 0)
    labelTitle:setPosition(cc.p(30, cellHeight/2))


    local labelExp = cc.Label:createWithSystemFont("", "Helvetica", 22)
    labelExp:setColor(cc.c3b(84, 50, 3))
    labelExp:setAnchorPoint(cc.p(0, 0.5))
    self:addChild(labelExp)
    labelExp:setDimensions(170, 0)
    labelExp:setPosition(cc.p(30, cellHeight/2 - 24))

    local ArmedPrizeNode = Drequire("game.MilitaryRank.ArmedPrizeNode")
    
    if (dic) then
        labelExp:setString(_lang_1("684944", dic.exp))

        local min = tonumber(dic["min"])
        local max = tonumber(dic["max"])
        
        if (min == max) then
            labelTitle:setString(_lang_1("171082", tostring(min)))
        else
            labelTitle:setString(_lang_2("171083", tostring(min), tostring(max)))
        end
        local itemArr = dic["item"] --arrayT
        local count = #itemArr
        for i = 0, count - 1, 1 do
            if (i > 4) then
                break
            end
            local reward = itemArr[i + 1] --dictT
            local cell = ArmedPrizeNode:create(reward, true)
            -- //auto cell=ArmedPrizeView:getPrizeNode(reward)
            cell:setDelegate(delegate)
            cell:setScale(0.6)
            cell:setPosition(cc.p(150+i*(cell:getContentSize().width*0.6+10), 108/2-cell:getContentSize().height*0.3))
            self:addChild(cell)
        end
    else
        local levelId = tonumber(levelId) + 100 * (CivilizationController:getCivilizationType()-1)
        levelId = tostring(levelId)
        local armedLevel = tonumber(CCCommonUtilsForLua:call("getPropById", levelId, "level"))
        -- labelTitle:setString(ArmedRankController:call("getArmedLevelName",armedLevel))
        labelTitle:setString(ArmedRankControllerInLua:getArmedLevelName(armedLevel))
        local armedHead = CCLoadSprite:createSprite(ArmedRankController:call("getArmedLevelIcon",armedLevel))
        self:addChild(armedHead)
        local px, py = labelTitle:getPosition()
        armedHead:setPosition(cc.p(px + 10, py))
        labelTitle:setPositionX(labelTitle:getPositionX()+armedHead:getContentSize().width+10)
        
        local effectInfo = ArmedRankController:call("getInstance"):call("getEffectInfoById", levelId)
        local labelEffect = cc.Label:createWithSystemFont("", "Helvetica", fontSize)
        labelEffect:setColor(cc.c3b(84, 50, 3))
        labelEffect:setAnchorPoint(cc.p(0, 0.5))
        self:addChild(labelEffect)
        labelEffect:setDimensions(270-armedHead:getContentSize().width, 0)
        labelEffect:setPosition(cc.p(350-armedHead:getContentSize().width+5, cellHeight/2))
        local strEffect = effectInfo:call("getDescFinal")
        if (strEffect == "") then
            strEffect = _lang("171075")
        end
        labelEffect:setString(strEffect)

        local size = labelEffect:getContentSize()
        self:setContentSize(cc.size(cellWidth, size.height+30))
        if sp then 
            sp:setScaleY((size.height+30)/(sp:getContentSize().height))
        end
        labelTitle:setPosition(cc.p(90, self:getContentSize().height/2))
        armedHead:setPosition(cc.p(40, self:getContentSize().height/2))
        labelEffect:setPosition(cc.p(300, self:getContentSize().height/2))
    end
    
    return true
end

return ArmedPrizeCell


