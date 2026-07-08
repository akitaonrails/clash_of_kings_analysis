local VipDetailCell = class("VipDetailCell",
	function()
        return cc.Layer:create() 
	end
)
VipDetailCell.__index = VipDetailCell

local function getValue(str)
    if type(str) == "string" then
        if string.find(str, "%%", -1) then
            return atoi(string.sub(str, 1, -2))
        end
    end

    return atoi(str)
end

function VipDetailCell:ctor(params)
    local  proxy = cc.CCBProxy:create()

    local  node  = CCBReaderLoad("Lua_VipDetailCell.ccbi", proxy, self)
    if(nil == node) then
        return
    end
    
    self:addChild(node)
    self.ccbNode = node
    self.index = params.index
    self.m_itemID = params.itemID
    self.key = params.key
    self:initData()
	return self
end

function VipDetailCell:initData()
    self.m_parse_result = {}
    if self.index > 10 then
        self.m_vipType = 2
        self.realVipLevel = self.index - 10
    else
        self.m_vipType = 1
        self.realVipLevel = self.index
    end
    local picFromId = "7100"
    if self.m_vipType == 1 then
        picFromId = "7091"
    end

    local picStr = CCCommonUtilsForLua:getPropById(picFromId, self.key)  -- icon

    local tbl = string.split(picStr, "|")
    -- dump(tbl)
    local pic = ""
    if #tbl == 1 then
        pic = tbl[1]
    else
        for _, tempPicStr in pairs(tbl) do
            local tmp = string.split(tempPicStr, ";")
            if #tmp == 2 then
                -- 第一个为限制等级，第二个为图片
                local useLv = tonumber(tmp[1])
                if self.realVipLevel >= useLv then
                    pic = tmp[2]
                else
                    break
                end
            end
        end
    end

    local head = CCLoadSprite:createSprite(pic, CCLoadSpriteType_DEFAULT)
    self.m_parse_result.pic = pic
    self.m_picNode:addChild(head)
    local scale = 80/head:getContentSize().width
    if scale > 1.0 then
        scale = 1
    end
    head:setScale(scale)

    local desFromId = "7099"
    if self.m_vipType == 1 then
        desFromId = "7090"
    end

    local desStr = CCCommonUtilsForLua:getPropById(desFromId, self.key) -- 描述
    local tbl = string.split(desStr, "|")
    local des = ""
    if #tbl == 1 then
        des = tbl[1]
    else
        for _, tempPicStr in pairs(tbl) do
            local tmp = string.split(tempPicStr, ";")
            if #tmp == 2 then
                -- 第一个为限制等级，第二个为图片
                local useLv = tonumber(tmp[1])
                if self.realVipLevel >= useLv then
                    des = tmp[2]
                else
                    break
                end
            end
        end
    end
    self.m_desText:setString(getLang(des))
    self.m_parse_result.des = getLang(des)
    

    local itemId = tonumber(self.m_itemID)
    local value1str = ""
    local showUp=false -- 有属性提高的权限，图标加一个闪烁的边框特效，显示向上的箭头
    local changeTColor=false -- 新开启的权限，图标加一个闪烁的边框特效，文字颜色换一个
    if self.m_vipType == 1 then -- vip
        local vipValStr = CCCommonUtilsForLua:getPropById(tostring(self.m_itemID), self.key) -- 加成
        if self.key == "troop" or self.key == "hero_challenge" then
            value1str = value1str.."+"..vipValStr
        elseif self.key=="speedup" then
            value1str = value1str..vipValStr..getLang("103033")  --103033=分钟
        else
            local tmp = string.split(vipValStr, "|")
            if #tmp == 1 then
                value1str = value1str.."+"..vipValStr.."%"
            elseif #tmp == 2 then
                if tmp[1] == "0" then
                    value1str = getLang(tmp[2])
                else
                    value1str = tmp[1] + getLang(tmp[2])
                end
            elseif #tmp == 3 then
                value1str = getLang(tmp[2], tmp[3])
            end
        end

        if itemId > 7000 then
            local lastVipValStr = CCCommonUtilsForLua:getPropById(tostring(itemId-1), self.key)     -- 加成
            if lastVipValStr=="0" then
                changeTColor = true
            elseif atoi(vipValStr)>atoi(lastVipValStr) then
                showUp = true
            end
        end
    else   -- svip
        local vipValStr = CCCommonUtilsForLua:getPropById(tostring(itemId), self.key)   --加成
        local curVal = 0
        if vipValStr ~= "" then
            local vec = string.split(vipValStr, "|")
            if #vec == 1 then
                value1str = vipValStr
                curVal = getValue(vipValStr)
            elseif #vec == 2 then
                if vec[1] == "0" then
                    value1str = getLang(vec[2])
                else
                    value1str = vec[1] .. getLang(vec[2])
                    curVal = getValue(vec[1]);
                end
            elseif #vec == 3 then
                value1str = getLang(vec[2], vec[3])
                curVal = getValue(vec[3])
            end
        end
        local lastVipValStr = CCCommonUtilsForLua:getPropById(tostring(itemId-1), self.key)     -- 加成
        if lastVipValStr=="0" then
            changeTColor = true
        else
            local lastVal = 0
            local vec = string.split(lastVipValStr, "|")
            if #vec == 1 then
                lastVal = getValue(lastVipValStr)
            elseif #vec==2 then
                if vec[1]=="0" then
                else
                    lastVal = getValue(vec[1])
                end
            elseif #vec == 3 then
                lastVal = getValue(vec[3])
            end
            if curVal > lastVal then
                showUp = true
            end
        end
    end

    self.m_desText:setColor(cc.c3b(236,220,170))
    self.m_valueText:setString(value1str)
    if changeTColor then
        self.m_valueText:setColor(cc.c3b(255,255,0))
    end
    self.m_upFlag:setVisible(showUp)
    
    self.m_touchBtn:setEnabled(false)
    self.m_giftNode:setVisible(false)

    if self.key=="gift_box" then
        self.m_desText:setColor(cc.c3b(252,179,9))
        self.m_valueText:setColor(cc.c3b(139,185,2))
        self.m_touchBtn:setEnabled(true)
        self.m_giftNode:setVisible(true)
        self.m_upFlag:setVisible(false)
        -- self:showGiftBoxParticle(1.0)
        self.m_vipDesId = des;
        self.m_parse_result.vipDesId = des
        -- self.this:scheduleOnce(schedule_selector(VipEffectCell_v2::showGiftBoxParticle), 0.1);
    end
    
end

function VipDetailCell:getParseResult(  )
    utils.dump( self.m_parse_result, 'VipDetailCell:getParseResult,,,,' )
    return self.m_parse_result
end

function VipDetailCell:showGiftBoxParticle(dt)
    self.m_parNode:removeAllChildren()
    self.m_parNode:setScale(0.85)

    for i = 0, 3 do
        local particle = ParticleController:call("createParticle", string.format("PocketNotice_%d", i))
        self.m_parNode:addChild(particle)
    end
end

function VipDetailCell:onTouchBegan(x, y)
    return false
end

function VipDetailCell:onTouchMoved(x, y)
end

function VipDetailCell:onTouchEnded(x, y)
end


function VipDetailCell:onClickTouchBtn()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local SVIPLevel = playerInfo:getProperty("SVIPLevel")
    local vipPoints = playerInfo:getProperty("vipPoints")
    
    local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
    local dict = {
        vipIndex = self.index,
        vipLevel = vipLevel,
        vipDes = self.m_vipDesId,
    }

    local lua_path = "game.generalTreasureBox.VipTreasureBoxView"
    package.loaded[lua_path] = nil
    local vipBoxView = require(lua_path):create(dict)
    PopupViewController:addPopupInView(vipBoxView, false)
end

return VipDetailCell