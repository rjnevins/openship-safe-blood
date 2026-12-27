/* Narrow OpenSSL 4.1 PQC shim for OpenShip Safe.
 * Exposes fixed-size ML-DSA-65 operations over raw key bytes.
 * OpenSSL's EVP APIs are audited native implementations; these bindings are
 * deliberately small and return only 1/0 status codes. */
#include <openssl/evp.h>
#include <openssl/params.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#define OS_MLDSA65_PUB 1952
#define OS_MLDSA65_PRIV 4032
#define OS_MLDSA65_SIG 3309

static EVP_PKEY *os_gen_key(const char *alg) {
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_name(NULL, alg, NULL);
    if (ctx == NULL) return NULL;
    if (EVP_PKEY_keygen_init(ctx) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY *pkey = NULL;
    if (EVP_PKEY_keygen(ctx, &pkey) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY_CTX_free(ctx);
    return pkey;
}

int openship_pqc_mldsa65_keygen(uint8_t *pub, uint8_t *priv) {
    EVP_PKEY *pkey = os_gen_key("ML-DSA-65");
    if (pkey == NULL) return 0;
    size_t publen = OS_MLDSA65_PUB;
    size_t privlen = OS_MLDSA65_PRIV;
    int ok = EVP_PKEY_get_raw_public_key(pkey, pub, &publen) > 0 && publen == OS_MLDSA65_PUB;
    if (ok) ok = EVP_PKEY_get_raw_private_key(pkey, priv, &privlen) > 0 && privlen == OS_MLDSA65_PRIV;
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mldsa65_sign(uint8_t *sig, const uint8_t *priv, const uint8_t *msg, size_t msglen) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_private_key_ex(NULL, "ML-DSA-65", NULL, priv, OS_MLDSA65_PRIV);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_pkey(NULL, pkey, NULL);
    EVP_SIGNATURE *sigalg = EVP_SIGNATURE_fetch(NULL, "ML-DSA-65", NULL);
    if (ctx == NULL || sigalg == NULL) {
        if (ctx != NULL) EVP_PKEY_CTX_free(ctx);
        if (sigalg != NULL) EVP_SIGNATURE_free(sigalg);
        EVP_PKEY_free(pkey);
        return 0;
    }
    int ok = EVP_PKEY_sign_message_init(ctx, sigalg, NULL) > 0;
    size_t siglen = OS_MLDSA65_SIG;
    if (ok) ok = EVP_PKEY_sign(ctx, sig, &siglen, msg, msglen) > 0;
    if (ok) ok = siglen == OS_MLDSA65_SIG;
    EVP_SIGNATURE_free(sigalg);
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mldsa65_verify(const uint8_t *pub, const uint8_t *sig, const uint8_t *msg, size_t msglen) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_public_key_ex(NULL, "ML-DSA-65", NULL, pub, OS_MLDSA65_PUB);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_pkey(NULL, pkey, NULL);
    EVP_SIGNATURE *sigalg = EVP_SIGNATURE_fetch(NULL, "ML-DSA-65", NULL);
    if (ctx == NULL || sigalg == NULL) {
        if (ctx != NULL) EVP_PKEY_CTX_free(ctx);
        if (sigalg != NULL) EVP_SIGNATURE_free(sigalg);
        EVP_PKEY_free(pkey);
        return 0;
    }
    int ok = EVP_PKEY_verify_message_init(ctx, sigalg, NULL) > 0;
    if (ok) ok = EVP_PKEY_verify(ctx, sig, OS_MLDSA65_SIG, msg, msglen) == 1;
    EVP_SIGNATURE_free(sigalg);
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}
