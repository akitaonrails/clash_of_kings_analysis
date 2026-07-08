local superClass = Drequire("game.RechargeLegend.RechargeLegendCell")
local RechargeLegendCellV1 = class("RechargeLegendCellV1", superClass)

-- RechargeLegendCellV1.m_bgHeight = 130
-- local icon_size = 80

function RechargeLegendCellV1:create(idx)
    local ret = RechargeLegendCellV1.new()
    Drequire("game.RechargeLegend.RechargeLegendCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    ret.ui.m_touchlayer:setSwallowsTouches(false)

    ret.refreshCell = self.refreshCell
    ret:initView()
    return ret
end

function RechargeLegendCellV1:offButtonY( offy )
    local btns = {self.ui.btn_Charge,self.ui.txt_btn}
    for k,v in ipairs(btns) do
        local oirY = v.m_oriY
        if not oirY then
            oirY = v:getPositionY()
            v.m_oriY = oirY
        end
        v:setPositionY(oirY + offy)
    end
end

function RechargeLegendCellV1:initView(  )
    -- 修改左上角文字
    local btnTxt = self.ui.m_btnTxt
    btnTxt:setAnchorPoint(cc.p(0,0.5))
    btnTxt:setPosition(cc.p(-261,0))
    btnTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)

    -- 
    local t_name = cc.LabelTTF:create()
    t_name:setColor(cc.c3b(255,255,255))
    t_name:setFontSize(18)
    t_name:setAnchorPoint(cc.p(1,0.5))
    t_name:setPosition(cc.p(630,15))
    self.ui.node_reward:addChild(t_name)
    self.m_qualifyTxt = t_name
end

function RechargeLegendCellV1:refreshCell(info , idx)
    -- utils.dump(info, "RechargeLegendCell:refreshCell,,,")
    if not info.type then
        return
    end

    if tonumber(info.type) == 1 or tonumber(info.type) == 3 then
        self.ui.node_title:setVisible(true)
        self.ui.node_reward:setVisible(false)
        if tonumber(info.type) == 1 then
            self.ui.txt_title:setString(getLang("9200238") .. info.costPoint) -- 9200238=本联盟充值总金币：
        else
            self.ui.txt_title:setString(getLang("9200239") .. info.costPoint) -- 9200239=本联盟充值总人数：
        end
    elseif tonumber(info.type) == 2 or tonumber(info.type) == 4 then
        self.ui.node_title:setVisible(false)
        self.ui.node_reward:setVisible(true)
        self.touchFunc = info.touchFunc
        self.parent = info.parent
        self.ui.m_baseNode:removeAllChildren()
        if tonumber(info.type) == 2 then 
            -- self.ui.m_btnTxt:setString(getLang("9200729", info.rewardMax)) -- 9200729=达到{0}金币
            -- test:133252  9461093
            self.ui.m_btnTxt:setString(getLang("9461093", info.costPoint,info.rewardMax)) -- 9200729=达到{0}金币
            self.m_qualifyTxt:setString(getLang("9461094",getLang(RechargeLegendController:getLimit(info._info.rewardLimit,"rewardLimit2Dialog"))))
            self:offButtonY(10)
        else
            self.ui.m_btnTxt:setString(getLang("9461104", info.costPoint,info.rewardMax)) -- 9200730=达到{0}人
            self.m_qualifyTxt:setString(getLang("9461094",getLang(RechargeLegendController:getLimit(info._info.rewardLimit,"rewardLimit2Dialog"))))
            self:offButtonY(10)
        end

        -- 0 没达到
        -- 1 已领取
        -- 2 联盟达到了条件但是个人不能领取
        if info.state then
            if info.state == "1.5" then
                self.ui.txt_btn:setString(getLang("101313")) -- 101313=领取
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_tips:setVisible(false)
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(false)
            elseif info.state == "1" then
                self.ui.txt_tips:setString(getLang("9200713")) -- 9200713=已发放
                self.ui.btn_Charge:setVisible(false)
                self.ui.txt_btn:setVisible(false)
                self.ui.txt_tips:setVisible(true)
            elseif info.state == "2" then
                self.ui.txt_btn:setString(getLang("101313")) -- 101313=领取
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_tips:setVisible(false)
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(true)
            end
        end
        self.reward = info.costReward
        self.cellNode = {}
        for k,v in pairs(info.costReward) do
            if tonumber(v.type) == 5 then
                self:addLabel(v.type , nil , v.value, k)
            elseif tonumber(v.type) == 7 then
                self:addLabel(v.type , v.value.id, v.value.num, k)    
            end
        end
    elseif info.type == 5 then
        self.touchFunc = info.touchFunc
        self.parent = info.parent
        self.ui.node_title:setVisible(false)
        self.ui.node_reward:setVisible(true)

        self.ui.m_baseNode:removeAllChildren()
        self.ui.m_btnTxt:setString(getLang("9461093", info.costPoint,info._info[1]))
        if info.costPoint and info._info and info._info[1] then
            local costNum = tonumber(info.costPoint)
            local totalNum = tonumber(info._info[1])
            if costNum < totalNum then
                self.ui.txt_btn:setString(getLang("101313")) -- 101313=领取
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_tips:setVisible(false)
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(false)
                self.m_qualifyTxt:setString(getLang("9461204"))
            else
                self.ui.txt_tips:setVisible(false)
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_btn:setString(getLang("9200805"))   -- 9200805=前往查看
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(true)
                self.m_qualifyTxt:setString(getLang("9200713"))
                self.m_qualifyTxt:setPositionX(self.m_qualifyTxt:getPositionX()-15)
            end
        end
        self:offButtonY(10)

        local goods_id = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():getGoodsIdByFlagId(info._info[2])
        goods_id = goods_id or "36001064"
        if goods_id then
            self.reward = {{type='7',value={id=goods_id,num='1'}}}
            self.cellNode = {}
            for k,v in pairs(self.reward) do
                if tonumber(v.type) == 5 then
                    self:addLabel(v.type , nil , v.value, k)
                elseif tonumber(v.type) == 7 then
                    self:addLabel(v.type , v.value.id, v.value.num, k)    
                end
            end
        end
    end

end

function RechargeLegendCellV1:onClickChargeBtn(  )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local res = playerInfo:call("isInAlliance")
    if res == true then
        require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():requestInfo()
    else
        LuaController:flyHint("", "", getLang("111138"))
    end
end

return RechargeLegendCellV1