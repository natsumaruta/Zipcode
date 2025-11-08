//
//  ZipcodeViewModel.swift
//  Zipcode
//
//  Created by yonezawanatsuko on 2025/11/08.
//

import Foundation
import Combine
import Alamofire


class ZipcodeViewModel:ObservableObject{
    @Published var results: [Address] = []//検索結果を入れる配列
    @Published var searchText = ""//テキストフィールドに入力した値を入れておく変数
    @Published var isPresented = false //アラートの表示・非表示を管理
    @Published var isEmpty = false//検索結果の住所の有無を管理
    
    
    let baseUrlStr = "https://zipcloud.ibsnet.co.jp/api/search"
    
    //リクエスト送信用のメソッド
    func requestAddressFromZipCloud(zipcode: String){
        
        //正規表現で数字７文字かチェック
        //！:~じゃないとき。
        if !isZipcode(enteredText: zipcode){
            //郵便番号じゃないとき
            isPresented = true//アラートを表示
            return
        }
        
        //リクエストに含ませるパラメータを用意(中身は検索する郵便番号)
        let parameters: [String: Any] = ["zipcode": zipcode]
    
        //Alamofireを使ってリクエストを送信
        AF.request(
            baseUrlStr,    //アクセスするURL,リクエストを送るためのURLの共通部分
            method: .get,  //GETリクエスト（情報を取りに行く）,HTTPメソッドを指定(GETの場合は省略可能)
            parameters: parameters  //リクエストに含ませるパラメータ
        )
        //返ってきたJSON（生データ）をZipCloudResponse という構造体に変換してくれる
        .responseDecodable(of: ZipCloudResponse.self) { response in
            //返ってきたレスポンス(response)を場合分けして処理.
            //ここでのresultはモディファイアの中で定義されているものなので自分で変数は作ってない。
            switch response.result {
            //通信成功時、value の中にレスポンスデータが入ってる！
            case .success(let value):
                //レスポンスに住所が無いときはreturnで処理を抜ける
                //結果があれば、それを self.results に代入。なければ処理を抜ける。
                guard let results = value.results else {
                    print("No Address")
                    self.isEmpty = true
                    self.isPresented = true
                    return
                }
                self.results = results
    
            // 通信失敗時
            //通信に失敗したらエラーを表示
            case .failure(let error):
                print(error)
            }
        }
    }
    
    func isZipcode(enteredText:String) -> Bool{
        //先頭から末尾まで、数字が7桁ちょうどの文字列
        let pattern = "^[0-9]{7}$"
        
        guard let regex = try? NSRegularExpression(pattern: pattern)else{
            return false
        }
        let matches = regex.matches(in:enteredText,range:NSRange(location: 0, length: enteredText.count))
        return matches.count == 1 ? true:false
    }
}
